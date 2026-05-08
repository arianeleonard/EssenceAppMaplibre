import 'dart:convert';
import 'dart:ui' as ui;

import 'package:app/business/gas_stations/fuel_type.dart';
import 'package:app/business/gas_stations/gas_station.dart';
import 'package:app/business/gas_stations/gas_stations_service.dart';
import 'package:app/business/gas_stations/price_color_calculator.dart';
import 'package:app/presentation/gas_station_map/widgets/cluster_marker_widget.dart';
import 'package:app/presentation/gas_station_map/widgets/gas_station_marker_widget.dart';
import 'package:app/presentation/mvvm/view_model.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:maplibre/maplibre.dart';
import 'package:supercluster/supercluster.dart';

const _sourceId = 'markers-source';

final class GasStationMapViewModel extends ViewModel {
  static const markersLayerId = 'markers-layer';

  final _service = GetIt.I<GasStationsService>();

  List<GasStation> _stations = [];
  FuelType _selectedFuelType = FuelType.regular;
  List<double> _currentPrices = [];
  GasStation? _selectedStation;
  bool _isLoading = false;
  bool _hasError = false;
  Geographic? _userLocation;
  bool _isUpdatingMarkers = false;
  double _devicePixelRatio = 1.0;

  final Map<String, bool> _registeredImages = {};

  SuperclusterImmutable<GasStation>? _supercluster;

  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  FuelType get selectedFuelType => _selectedFuelType;
  GasStation? get selectedStation => _selectedStation;
  List<double> get currentPrices => _currentPrices;

  GasStation? stationById(String id) {
    try {
      return _stations.firstWhere((s) => s.id == id);
    } on StateError {
      return null;
    }
  }

  Future<void> init() async {
    if (_isLoading || _stations.isNotEmpty) return;
    _isLoading = true;
    _hasError = false;
    notifyListeners();

    try {
      _stations = await _service.fetchStations();
      _rebuildClusterIndex();
      _recomputePrices();
    } catch (e, st) {
      debugPrint('[GasStationMapViewModel] fetchStations error: $e\n$st');
      _hasError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> initNativeLayers(MapController controller) async {
    final style = controller.style;
    if (style == null) return;
    _registeredImages.clear();
    _devicePixelRatio =
        ui.PlatformDispatcher.instance.views.first.devicePixelRatio;

    await style.addSource(
      const GeoJsonSource(
        id: _sourceId,
        data: '{"type":"FeatureCollection","features":[]}',
      ),
    );

    await style.addLayer(
      SymbolStyleLayer(
        id: markersLayerId,
        sourceId: _sourceId,
        layout: {
          'icon-image': ['get', 'icon-image'],
          'icon-anchor': [
            'match',
            ['get', 'marker-type'],
            'station',
            'bottom',
            'center',
          ],
          'icon-allow-overlap': true,
          'icon-ignore-placement': true,
          'icon-size': 1.0 / _devicePixelRatio,
        },
      ),
    );
  }

  void selectFuelType(FuelType type) {
    if (_selectedFuelType == type) return;
    _selectedFuelType = type;
    _recomputePrices();
    notifyListeners();
  }

  void selectStation(GasStation station) {
    _selectedStation = station;
    notifyListeners();
  }

  void clearSelectedStation() {
    if (_selectedStation == null) return;
    _selectedStation = null;
    notifyListeners();
  }

  Future<void> initUserLocation(MapController controller) async {
    if (!MapController.userLocationIsSupported) return;

    final permManager = PermissionManager();
    if (permManager.runtimePermissionsRequired) {
      final granted = await permManager.requestLocationPermissions(
        explanation: 'Pour centrer la carte sur votre position actuelle.',
      );
      if (!granted) return;
    }

    await controller.enableLocation();

    try {
      final position = await Geolocator.getCurrentPosition();
      _userLocation = Geographic(
        lon: position.longitude,
        lat: position.latitude,
      );
      await controller.animateCamera(center: _userLocation!, zoom: 12);
    } catch (_) {
      // Location unavailable — stay on default Quebec view.
    }
  }

  Future<void> centerOnUserLocation(MapController controller) async {
    if (_userLocation == null) {
      await initUserLocation(controller);
      return;
    }
    await controller.animateCamera(center: _userLocation!, zoom: 12);
  }

  Future<void> updateVisibleMarkers(MapController controller) async {
    if (_supercluster == null) return;
    if (_isUpdatingMarkers) return;
    final style = controller.style;
    if (style == null) return;

    _isUpdatingMarkers = true;
    try {
      final bounds = controller.getVisibleRegion();
      final zoom = controller.getCamera().zoom.toInt();

      final elements = _supercluster!.search(
        bounds.longitudeWest,
        bounds.latitudeSouth,
        bounds.longitudeEast,
        bounds.latitudeNorth,
        zoom,
      );

      final features = <Map<String, dynamic>>[];
      final newImages = <String, ({Widget widget, Size logicalSize})>{};

      for (final element in elements) {
        element.handle(
          cluster: (cluster) {
            final data = cluster.clusterData as StationClusterData?;
            final minPrice = data?.minPriceFor(_selectedFuelType);
            final color = PriceColorCalculator.colorFor(
              minPrice,
              _currentPrices,
            );
            final imageId = _clusterImageId(
              color,
              cluster.childPointCount,
              minPrice,
            );

            if (!_registeredImages.containsKey(imageId)) {
              newImages[imageId] = (
                widget: ClusterMarkerWidget(
                  count: cluster.childPointCount,
                  minPrice: minPrice,
                  color: color,
                  onTap: () {},
                ),
                logicalSize: ClusterMarkerWidget.markerSize,
              );
            }

            features.add({
              'type': 'Feature',
              'geometry': {
                'type': 'Point',
                'coordinates': [cluster.longitude, cluster.latitude],
              },
              'properties': {
                'icon-image': imageId,
                'marker-type': 'cluster',
                'cluster-lon': cluster.longitude,
                'cluster-lat': cluster.latitude,
                'cluster-zoom': (zoom + 2).toDouble(),
              },
            });
          },
          point: (point) {
            final station = point.originalPoint;
            final price = station.priceFor(_selectedFuelType);
            final color = PriceColorCalculator.colorFor(price, _currentPrices);
            final imageId = _stationImageId(color, price);

            if (!_registeredImages.containsKey(imageId)) {
              newImages[imageId] = (
                widget: GasStationMarkerWidget(
                  price: price,
                  color: color,
                  onTap: () {},
                ),
                logicalSize: GasStationMarkerWidget.markerSize,
              );
            }

            features.add({
              'type': 'Feature',
              'id': station.id,
              'geometry': {
                'type': 'Point',
                'coordinates': [station.longitude, station.latitude],
              },
              'properties': {
                'icon-image': imageId,
                'marker-type': 'station',
                'station-id': station.id,
              },
            });
          },
        );
      }

      for (final entry in newImages.entries) {
        await style.addImageFromWidget(
          id: entry.key,
          widget: entry.value.widget,
          logicalSize: entry.value.logicalSize,
          imageSize: Size(
            entry.value.logicalSize.width * _devicePixelRatio,
            entry.value.logicalSize.height * _devicePixelRatio,
          ),
        );
        _registeredImages[entry.key] = true;
      }

      await style.updateGeoJsonSource(
        id: _sourceId,
        data: jsonEncode({'type': 'FeatureCollection', 'features': features}),
      );
    } finally {
      _isUpdatingMarkers = false;
    }
  }

  void _rebuildClusterIndex() {
    _supercluster = SuperclusterImmutable<GasStation>(
      getX: (s) => s.longitude,
      getY: (s) => s.latitude,
      maxZoom: 14,
      radius: 50,
      extractClusterData: StationClusterData.fromStation,
    )..load(_stations);
  }

  void _recomputePrices() {
    _currentPrices = PriceColorCalculator.extractPrices(
      _stations,
      _selectedFuelType,
    );
  }

  static String _stationImageId(Color color, double? price) {
    final priceStr = price != null ? price.toStringAsFixed(1) : 'nd';
    return 'st_${color.toARGB32().toRadixString(16)}_$priceStr';
  }

  static String _clusterImageId(Color color, int count, double? price) {
    final priceStr = price != null ? price.toStringAsFixed(1) : 'nd';
    return 'cl_${color.toARGB32().toRadixString(16)}_${count}_$priceStr';
  }
}
