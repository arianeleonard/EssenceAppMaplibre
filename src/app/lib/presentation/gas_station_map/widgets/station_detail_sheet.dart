import 'package:app/business/gas_stations/fuel_type.dart';
import 'package:app/business/gas_stations/gas_station.dart';
import 'package:app/business/gas_stations/price_color_calculator.dart';
import 'package:flutter/material.dart';

final class StationDetailSheet extends StatelessWidget {
  final GasStation station;
  final FuelType selectedFuelType;
  final List<double> allPrices;
  final VoidCallback onClose;

  const StationDetailSheet({
    super.key,
    required this.station,
    required this.selectedFuelType,
    required this.allPrices,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CloseBar(onClose: onClose),
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(station: station),
                const Divider(height: 24),
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  text: '${station.address}, ${station.postalCode}',
                ),
                const SizedBox(height: 8),
                _InfoRow(icon: Icons.map_outlined, text: station.region),
                const Divider(height: 24),
                _PricesSection(
                  station: station,
                  selectedFuelType: selectedFuelType,
                  allPrices: allPrices,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CloseBar extends StatelessWidget {
  final VoidCallback onClose;

  const _CloseBar({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [IconButton(icon: const Icon(Icons.close), onPressed: onClose)],
    );
  }
}

class _Header extends StatelessWidget {
  final GasStation station;

  const _Header({required this.station});

  @override
  Widget build(BuildContext context) {
    final isOperating = station.status.contains('opération');
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                station.name,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                station.brand,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isOperating ? Colors.green.shade100 : Colors.red.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            station.status,
            style: TextStyle(
              fontSize: 12,
              color: isOperating ? Colors.green.shade800 : Colors.red.shade800,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}

class _PricesSection extends StatelessWidget {
  final GasStation station;
  final FuelType selectedFuelType;
  final List<double> allPrices;

  const _PricesSection({
    required this.station,
    required this.selectedFuelType,
    required this.allPrices,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Prix',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...FuelType.values.map(
          (type) => _PriceRow(
            fuelType: type,
            price: station.priceFor(type),
            isSelected: type == selectedFuelType,
            allPrices: allPrices,
          ),
        ),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  final FuelType fuelType;
  final double? price;
  final bool isSelected;
  final List<double> allPrices;

  const _PriceRow({
    required this.fuelType,
    required this.price,
    required this.isSelected,
    required this.allPrices,
  });

  @override
  Widget build(BuildContext context) {
    final color = PriceColorCalculator.colorFor(price, allPrices);
    final priceLabel = price != null
        ? '${price!.toStringAsFixed(1)}¢/L'
        : 'N/D';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? color.withAlpha(38) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? color : Colors.grey.shade200,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              fuelType.displayName,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            priceLabel,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
