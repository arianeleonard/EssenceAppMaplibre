import 'package:app/business/gas_stations/fuel_type.dart';
import 'package:app/business/gas_stations/gas_station.dart';
import 'package:flutter/material.dart';
import 'package:supercluster/supercluster.dart';

final class StationClusterData extends ClusterDataBase {
  final double? minPriceRegular;
  final double? minPriceSuper;
  final double? minPriceDiesel;

  StationClusterData({
    this.minPriceRegular,
    this.minPriceSuper,
    this.minPriceDiesel,
  });

  factory StationClusterData.fromStation(GasStation station) =>
      StationClusterData(
        minPriceRegular: station.priceRegular,
        minPriceSuper: station.priceSuper,
        minPriceDiesel: station.priceDiesel,
      );

  double? minPriceFor(FuelType type) => switch (type) {
    FuelType.regular => minPriceRegular,
    FuelType.super_ => minPriceSuper,
    FuelType.diesel => minPriceDiesel,
  };

  @override
  StationClusterData combine(StationClusterData other) => StationClusterData(
    minPriceRegular: _min(minPriceRegular, other.minPriceRegular),
    minPriceSuper: _min(minPriceSuper, other.minPriceSuper),
    minPriceDiesel: _min(minPriceDiesel, other.minPriceDiesel),
  );

  static double? _min(double? a, double? b) {
    if (a == null) return b;
    if (b == null) return a;
    return a < b ? a : b;
  }
}

final class GasStationMarkerWidget extends StatelessWidget {
  static const Size markerSize = Size(72, 34);

  final double? price;
  final Color color;
  final VoidCallback onTap;

  const GasStationMarkerWidget({
    super.key,
    required this.price,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final priceLabel = price != null ? '${price!.toStringAsFixed(1)}¢' : 'N/D';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: markerSize.width,
        height: markerSize.height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.local_gas_station, size: 16, color: Colors.white),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                priceLabel,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
