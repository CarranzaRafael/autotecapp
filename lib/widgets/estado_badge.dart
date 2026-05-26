import 'package:flutter/material.dart';
import 'package:autotecapp/core/theme/app_theme.dart';
import 'package:autotecapp/models/index.dart';

/// Colored chip badge showing the current order status with icon and label
class EstadoBadge extends StatelessWidget {
  final OrderStatus status;
  final bool small;

  const EstadoBadge({super.key, required this.status, this.small = false});

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    final icon = statusIcon(status);
    final fontSize = small ? 10.0 : 12.0;
    final iconSize = small ? 12.0 : 14.0;
    final padding = small
        ? const EdgeInsets.symmetric(horizontal: 6, vertical: 2)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 4);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: color),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
