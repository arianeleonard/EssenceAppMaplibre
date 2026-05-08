import 'dart:async';

import 'package:app/presentation/gas_station_map/gas_station_map_viewmodel.dart';
import 'package:app/presentation/gas_station_map/widgets/fuel_type_selector.dart';
import 'package:app/presentation/gas_station_map/widgets/station_detail_sheet.dart';
import 'package:app/presentation/mvvm/mvvm_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:maplibre/maplibre.dart';

String get _mapTilerStyleUrl {
  final key = dotenv.env['MAPTILER_API_KEY'] ?? '';
  return 'https://api.maptiler.com/maps/streets-v2/style.json?key=$key';
}

final class GasStationMapPage extends MvvmWidget<GasStationMapViewModel> {
  const GasStationMapPage({super.key});

  @override
  GasStationMapViewModel getViewModel() => GasStationMapViewModel();

  @override
  Widget build(BuildContext context, GasStationMapViewModel viewModel) {
    return _GasStationMapView(viewModel: viewModel);
  }
}

/// Stateful inner widget so we can hold the [MapController] reference.
final class _GasStationMapView extends StatefulWidget {
  final GasStationMapViewModel viewModel;

  const _GasStationMapView({required this.viewModel});

  @override
  State<_GasStationMapView> createState() => _GasStationMapViewState();
}

final class _GasStationMapViewState extends State<_GasStationMapView> {
  MapController? _mapController;
  Timer? _throttleTimer;
  bool _pendingUpdate = false;

  GasStationMapViewModel get _vm => widget.viewModel;

  static const _throttleDuration = Duration(milliseconds: 150);

  void _scheduleMarkerUpdate() {
    if (_mapController == null) return;
    if (_throttleTimer == null || !_throttleTimer!.isActive) {
      // Leading edge: update immediately, start cooldown.
      _vm.updateVisibleMarkers(_mapController!);
      _pendingUpdate = false;
      _throttleTimer = Timer(_throttleDuration, () {
        if (_pendingUpdate && _mapController != null) {
          _vm.updateVisibleMarkers(_mapController!);
          _pendingUpdate = false;
        }
      });
    } else {
      // Within cooldown: mark a trailing update.
      _pendingUpdate = true;
    }
  }

  @override
  void dispose() {
    _throttleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          MapLibreMap(
            options: MapOptions(
              initCenter: const Geographic(lon: -71.2, lat: 46.8),
              initZoom: 7,
              initStyle: _mapTilerStyleUrl,
            ),
            onMapCreated: (controller) => _mapController = controller,
            onStyleLoaded: (_) async {
              if (_mapController == null) return;
              await _vm.init();
              if (mounted) await _vm.initNativeLayers(_mapController!);
              if (mounted) await _vm.updateVisibleMarkers(_mapController!);
              if (mounted) await _vm.initUserLocation(_mapController!);
            },
            onEvent: (event) async {
              if (event is MapEventMoveCamera) {
                _scheduleMarkerUpdate();
              }
              if (event is MapEventCameraIdle && _mapController != null) {
                // Final authoritative update once movement fully stops.
                _throttleTimer?.cancel();
                _pendingUpdate = false;
                await _vm.updateVisibleMarkers(_mapController!);
              }
              if (event is MapEventClick && _mapController != null) {
                final features = _mapController!.featuresAtPoint(
                  event.screenPoint,
                  layerIds: [GasStationMapViewModel.markersLayerId],
                );
                if (features.isEmpty) {
                  _vm.clearSelectedStation();
                  return;
                }
                final props = features.first.properties;
                final type = props['marker-type'] as String?;
                if (type == 'station') {
                  final stationId = props['station-id'] as String?;
                  if (stationId != null) {
                    final station = _vm.stationById(stationId);
                    if (station != null) _vm.selectStation(station);
                  }
                } else if (type == 'cluster') {
                  final lon = (props['cluster-lon'] as num?)?.toDouble();
                  final lat = (props['cluster-lat'] as num?)?.toDouble();
                  final zoom = (props['cluster-zoom'] as num?)?.toDouble();
                  if (lon != null && lat != null && zoom != null) {
                    await _mapController!.animateCamera(
                      center: Geographic(lon: lon, lat: lat),
                      zoom: zoom,
                    );
                  }
                }
              }
            },
            children: [const SourceAttribution()],
          ),
          if (_vm.isLoading)
            const Positioned(
              top: 60,
              left: 0,
              right: 0,
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_vm.hasError)
            Positioned(
              top: 60,
              left: 16,
              right: 16,
              child: Material(
                borderRadius: BorderRadius.circular(8),
                color: Colors.red.shade100,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Erreur lors du chargement des stations.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Center(
                child: FuelTypeSelector(
                  selectedFuelType: _vm.selectedFuelType,
                  onChanged: (type) async {
                    _vm.selectFuelType(type);
                    if (_mapController != null) {
                      await _vm.updateVisibleMarkers(_mapController!);
                    }
                  },
                ),
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 32,
            child: FloatingActionButton(
              heroTag: 'locate_me',
              onPressed: () {
                if (_mapController != null) {
                  _vm.centerOnUserLocation(_mapController!);
                }
              },
              child: const Icon(Icons.my_location),
            ),
          ),
          if (_vm.selectedStation != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _StationSheet(vm: _vm),
            ),
        ],
      ),
    );
  }
}

final class _StationSheet extends StatelessWidget {
  final GasStationMapViewModel vm;

  const _StationSheet({required this.vm});

  @override
  Widget build(BuildContext context) {
    return StationDetailSheet(
      station: vm.selectedStation!,
      selectedFuelType: vm.selectedFuelType,
      allPrices: vm.currentPrices,
      onClose: vm.clearSelectedStation,
    );
  }
}
