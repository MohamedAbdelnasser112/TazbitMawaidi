import 'package:flutter/material.dart';

import '../models/item_enums.dart';
import '../theme/app_theme.dart';

/// شارة صغيرة تعرض اسم القسم بلونه.
class SectionBadge extends StatelessWidget {
  const SectionBadge({super.key, required this.section, this.compact = false});

  final ItemSection section;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: section.tint.a(isDark ? 0.20 : 0.14),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(section.icon, size: compact ? 9 : 10, color: section.color),
          const SizedBox(width: 5),
          Text(
            compact ? section.shortTitle : section.title,
            style: AppTheme.style(
              isDark: isDark,
              size: compact ? 10 : 11,
              weight: FontWeight.w700,
              color: section.color,
            ),
          ),
        ],
      ),
    );
  }
}

/// شارة الحالة.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final ItemStatus status;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: status.tint.a(isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: status.color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            status.title,
            style: AppTheme.style(
              isDark: isDark,
              size: 10,
              weight: FontWeight.w700,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}

/// شارة الأولوية.
class PriorityPill extends StatelessWidget {
  const PriorityPill({super.key, required this.priority});

  final ItemPriority priority;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: priority.tint.a(isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(priority.icon, size: 9, color: priority.color),
          const SizedBox(width: 4),
          Text(
            priority.title,
            style: AppTheme.style(
              isDark: isDark,
              size: 10,
              weight: FontWeight.w700,
              color: priority.color,
            ),
          ),
        ],
      ),
    );
  }
}

/// صف معلومة داخل صفحة التفاصيل.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.valueColor,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 13, color: AppTheme.accent.solid),
            const SizedBox(width: 7),
          ],
          Text(
            label,
            style: AppTheme.style(
              isDark: isDark,
              size: 12,
              weight: FontWeight.w500,
              color: AppTheme.textSecondary(isDark),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTheme.style(
                isDark: isDark,
                size: 12,
                weight: FontWeight.w700,
                color: valueColor ?? AppTheme.textPrimary(isDark),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
