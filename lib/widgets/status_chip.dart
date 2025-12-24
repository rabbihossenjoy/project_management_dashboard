import 'package:flutter/material.dart';

class StatusChip extends StatelessWidget {
  final String status;
  final double? size;

  const StatusChip({
    super.key,
    required this.status,
    this.size,
  });

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'done':
      case 'completed':
        return Colors.green;
      case 'in progress':
      case 'active':
      case 'development':
        return Colors.blue;
      case 'not started':
        return Colors.grey;
      case 'review':
        return Colors.orange;
      case 'testing':
        return Colors.purple;
      case 'on hold':
        return Colors.amber;
      case 'cancelled':
        return Colors.red;
      case 'not done':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'done':
      case 'completed':
        return Icons.check_circle;
      case 'in progress':
      case 'active':
        return Icons.refresh;
      case 'not started':
        return Icons.schedule;
      case 'review':
        return Icons.visibility;
      case 'testing':
        return Icons.bug_report;
      case 'on hold':
        return Icons.pause_circle;
      case 'cancelled':
        return Icons.cancel;
      case 'not done':
        return Icons.close;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getStatusColor(status);
    final icon = _getStatusIcon(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: size ?? 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(
              fontSize: size ?? 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
