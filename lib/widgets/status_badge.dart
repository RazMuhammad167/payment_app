import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/models/order.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
  });

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color foreground;

    switch (status) {
      case OrderStatus.pending:
        background = AppTheme.gold.withValues(alpha: 0.18);
        foreground = const Color(0xFF8A5A00);
        break;
      case OrderStatus.processing:
        background = AppTheme.sky;
        foreground = const Color(0xFF114A8B);
        break;
      case OrderStatus.shipped:
        background = const Color(0xFFE6F4FF);
        foreground = const Color(0xFF0B5CAB);
        break;
      case OrderStatus.delivered:
        background = const Color(0xFFE9FBF4);
        foreground = const Color(0xFF0A7A56);
        break;
      case OrderStatus.cancelled:
        background = const Color(0xFFFFE8E5);
        foreground = const Color(0xFFB8331D);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}
