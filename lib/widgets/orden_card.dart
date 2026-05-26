import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/widgets/estado_badge.dart';

/// Card widget displaying a summary of a work order in lists
class OrdenCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;

  const OrdenCard({super.key, required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row: order number + status badge
              Row(
                children: [
                  Text(
                    order.orderNumber,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  EstadoBadge(status: order.status),
                ],
              ),
              const SizedBox(height: 8),
              // Vehicle info
              Row(
                children: [
                  const Icon(Icons.directions_car,
                      size: 15, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    '${order.plate}  •  ${order.vehicleModel}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Client info
              Row(
                children: [
                  const Icon(Icons.person_outline,
                      size: 15, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      order.clientName,
                      style: const TextStyle(fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Entry date
              Row(
                children: [
                  const Icon(Icons.calendar_today,
                      size: 13, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    'Ingreso: ${dateFormat.format(order.entryDate)}',
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
