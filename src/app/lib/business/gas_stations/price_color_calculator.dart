import 'package:app/business/gas_stations/fuel_type.dart';
import 'package:app/business/gas_stations/gas_station.dart';
import 'package:flutter/material.dart';

abstract final class PriceColorCalculator {
  static Color colorFor(double? price, List<double> allPrices) {
    if (price == null || allPrices.isEmpty) return Colors.grey.shade400;
    final sorted = List<double>.from(allPrices)..sort();
    final p25 = sorted[((sorted.length - 1) * 0.25).floor()];
    final p50 = sorted[((sorted.length - 1) * 0.50).floor()];
    final p75 = sorted[((sorted.length - 1) * 0.75).floor()];

    if (price <= p25) return Colors.green.shade400;
    if (price <= p50) return Colors.yellow.shade600;
    if (price <= p75) return Colors.orange.shade400;
    return Colors.red.shade400;
  }

  static List<double> extractPrices(List<GasStation> stations, FuelType type) =>
      stations.map((s) => s.priceFor(type)).whereType<double>().toList();
}
