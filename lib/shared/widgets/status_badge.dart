import 'package:flutter/material.dart';

// Equivalent of Angular's status-badge component used across the portal
// Handles all status strings from the backend automatically
class StatusBadge extends StatelessWidget {
  final String status;
  final bool   small;

  const StatusBadge({super.key, required this.status, this.small = false});

  Color get _color {
    switch (status.toUpperCase()) {
      case 'APPROVED':
      case 'ACTIVE':
      case 'ACCEPTED':
      case 'REGISTERED':
        return const Color(0xFF1A7A4A);

      case 'PENDING_REVIEW':
      case 'PENDING':
      case 'SUBMITTED':
      case 'IN_PROGRESS':
        return const Color(0xFFE65100);

      case 'DRAFT':
        return const Color(0xFF1565C0);

      case 'REJECTED':
      case 'INACTIVE':
      case 'CANCELLED':
      case 'OVERDUE':
        return const Color(0xFFC62828);

      default:
        return const Color(0xFF6B7A8D);
    }
  }

  String get _label {
    switch (status.toUpperCase()) {
      case 'PENDING_REVIEW': return 'Pending Review';
      case 'IN_PROGRESS':    return 'In Progress';
      default:
        // "SOME_STATUS" → "Some Status"
        return status
            .replaceAll('_', ' ')
            .split(' ')
            .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
            .join(' ');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8  : 10,
        vertical:   small ? 3  : 5,
      ),
      decoration: BoxDecoration(
        color:        _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border:       Border.all(color: _color.withValues(alpha: 0.3)),
      ),
      child: Text(
        _label,
        style: TextStyle(
          color:       _color,
          fontSize:    small ? 10 : 12,
          fontWeight:  FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
