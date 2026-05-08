import 'package:app/business/gas_stations/fuel_type.dart';
import 'package:flutter/material.dart';

final class FuelTypeSelector extends StatelessWidget {
  final FuelType selectedFuelType;
  final ValueChanged<FuelType> onChanged;

  const FuelTypeSelector({
    super.key,
    required this.selectedFuelType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: SegmentedButton<FuelType>(
        segments: FuelType.values
            .map(
              (type) =>
                  ButtonSegment(value: type, label: Text(type.displayName)),
            )
            .toList(),
        selected: {selectedFuelType},
        onSelectionChanged: (selection) => onChanged(selection.first),
        style: SegmentedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
    );
  }
}
