import 'package:flutter/material.dart';
import '../models/equipment.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final EquipmentStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (status) {
      EquipmentStatus.available => ('Available', Colors.green, Icons.check_circle_outline),
      EquipmentStatus.lowStock => ('Available', Colors.green, Icons.check_circle_outline),
      EquipmentStatus.issued => ('Issued Out', Colors.red, Icons.remove_circle_outline),
      EquipmentStatus.damaged => ('Damaged', Colors.grey, Icons.build_circle_outlined),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color.shade800),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color.shade900,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}