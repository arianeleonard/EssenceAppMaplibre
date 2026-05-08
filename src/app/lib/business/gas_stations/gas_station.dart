import 'package:app/access/gas_stations/data/gas_station_feature_data.dart';
import 'package:app/business/gas_stations/fuel_type.dart';
import 'package:equatable/equatable.dart';

final class GasStation extends Equatable {
  final String id;
  final String name;
  final String brand;
  final String address;
  final String postalCode;
  final String region;
  final String status;
  final double latitude;
  final double longitude;
  final double? priceRegular;
  final double? priceSuper;
  final double? priceDiesel;

  const GasStation({
    required this.id,
    required this.name,
    required this.brand,
    required this.address,
    required this.postalCode,
    required this.region,
    required this.status,
    required this.latitude,
    required this.longitude,
    this.priceRegular,
    this.priceSuper,
    this.priceDiesel,
  });

  factory GasStation.fromData(GasStationFeatureData data) => GasStation(
    id: '${data.name}_${data.postalCode}',
    name: data.name,
    brand: data.brand,
    address: data.address,
    postalCode: data.postalCode,
    region: data.region,
    status: data.status,
    latitude: data.latitude,
    longitude: data.longitude,
    priceRegular: data.priceFor(FuelType.regular.gasTypeLabel),
    priceSuper: data.priceFor(FuelType.super_.gasTypeLabel),
    priceDiesel: data.priceFor(FuelType.diesel.gasTypeLabel),
  );

  double? priceFor(FuelType type) => switch (type) {
    FuelType.regular => priceRegular,
    FuelType.super_ => priceSuper,
    FuelType.diesel => priceDiesel,
  };

  @override
  List<Object?> get props => [id];
}
