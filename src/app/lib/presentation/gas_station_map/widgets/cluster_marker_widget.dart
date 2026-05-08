import 'package:flutter/material.dart';

final class ClusterMarkerWidget extends StatelessWidget {
  static const Size markerSize = Size(44, 44);

  final int count;
  final double? minPrice;
  final Color color;
  final VoidCallback onTap;

  const ClusterMarkerWidget({
    super.key,
    required this.count,
    required this.minPrice,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final label = minPrice != null ? '${minPrice!.toStringAsFixed(1)}¢' : 'N/D';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: markerSize.width,
        height: markerSize.height,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 8, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
