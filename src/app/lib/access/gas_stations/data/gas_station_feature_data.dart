import 'package:app/access/gas_stations/data/gas_price_data.dart';

final class GasStationFeatureData {
  final String name;
  final String brand;
  final String status;
  final String address;
  final String postalCode;
  final String region;
  final List<GasPriceData> prices;
  final double latitude;
  final double longitude;

  const GasStationFeatureData({
    required this.name,
    required this.brand,
    required this.status,
    required this.address,
    required this.postalCode,
    required this.region,
    required this.prices,
    required this.latitude,
    required this.longitude,
  });

  factory GasStationFeatureData.fromGeoJsonFeature(
    Map<String, dynamic> feature,
  ) {
    final coordinates = feature['geometry']['coordinates'] as List<dynamic>;
    final props = feature['properties'] as Map<String, dynamic>;
    final pricesList = (props['Prices'] as List<dynamic>)
        .map((e) => GasPriceData.fromJson(e as Map<String, dynamic>))
        .toList();

    return GasStationFeatureData(
      name: props['Name'] as String? ?? '',
      brand: props['brand'] as String? ?? '',
      status: props['Status'] as String? ?? '',
      address: props['Address'] as String? ?? '',
      postalCode: props['PostalCode'] as String? ?? '',
      region: props['Region'] as String? ?? '',
      prices: pricesList,
      longitude: (coordinates[0] as num).toDouble(),
      latitude: (coordinates[1] as num).toDouble(),
    );
  }

  double? priceFor(String gasTypeLabel) {
    try {
      return prices.firstWhere((p) => p.gasType == gasTypeLabel).parsePrice();
    } on StateError {
      return null;
    }
  }
}
