import 'package:flutter/material.dart';

import '../models/app_item.dart';
import '../models/item_enums.dart';
import '../theme/app_theme.dart';
import '../utils/app_date.dart';
import 'badges.dart';
import 'glass_card.dart';

/// صف عنصر داخل القوائم.
class ItemRow extends StatelessWidget {
  const ItemRow({super.key, required this.item, this.heroTag});

  final AppItem item;

  /// وسم مشترك مع صفحة التفاصيل لتنفيذ انتقال الكارت إلى الصفحة.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final String subtitle = _subtitle();
    final DateTime? target = item.effectiveDate;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppTheme.cardFill(isDark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: item.isOverdue
              ? const Color(0x59EF4444)
              : AppTheme.cardStroke(isDark),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _iconBubble(),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        item.title.isEmpty ? 'بدون اسم' : item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.style(
                          isDark: isDark,
                          size: 14,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (item.priority == ItemPriority.high ||
                        item.priority == ItemPriority.urgent) ...<Widget>[
                      const SizedBox(width: 6),
                      Icon(Icons.flag, size: 11, color: item.priority.color),
                    ],
                  ],
                ),
                if (target != null) ...<Widget>[
                  const SizedBox(height: 5),
                  _dateLine(isDark, target),
                ],
                if (subtitle.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.style(
                      isDark: isDark,
                      size: 11,
                      color: AppTheme.textTertiary(isDark),
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 7),
                Row(
                  children: <Widget>[
                    StatusPill(status: item.status),
                    if (item.section == ItemSection.needsTweaks &&
                        item.tweakChecks.isNotEmpty) ...<Widget>[
                      const SizedBox(width: 6),
                      _tweakPill(isDark),
                    ],
                    const Spacer(),
                    if (!item.notificationsEnabled)
                      Icon(
                        Icons.notifications_off,
                        size: 11,
                        color: AppTheme.textTertiary(isDark),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBubble() {
    final Widget bubble = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[item.section.color, item.section.tint.mix(0.30)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(item.section.icon, size: 15, color: Colors.white),
    );
    if (heroTag == null) return bubble;
    return Hero(tag: heroTag!, child: bubble);
  }

  Widget _dateLine(bool isDark, DateTime target) {
    final bool overdue = item.isOverdue;
    return Row(
      children: <Widget>[
        Icon(
          Icons.schedule,
          size: 11,
          color: overdue ? const Color(0xFFEF4444) : AppTheme.textSecondary(isDark),
        ),
        const SizedBox(width: 5),
        Text(
          AppDate.badge(target),
          style: AppTheme.style(
            isDark: isDark,
            size: 11,
            weight: FontWeight.w500,
            color: overdue ? const Color(0xFFEF4444) : AppTheme.textSecondary(isDark),
          ),
        ),
        if (overdue) ...<Widget>[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xD9EF4444),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'متأخر',
              style: AppTheme.style(
                isDark: isDark,
                size: 8,
                weight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _tweakPill(bool isDark) {
    final Tint tint = ItemSection.needsTweaks.tint;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: tint.a(isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.checklist, size: 9, color: tint.solid),
          const SizedBox(width: 4),
          Text(
            '${item.completedTweakCount}/${item.tweakChecks.length}',
            style: AppTheme.style(
              isDark: isDark,
              size: 9,
              weight: FontWeight.w700,
              color: tint.solid,
            ),
          ),
        ],
      ),
    );
  }

  String _subtitle() {
    switch (item.section) {
      case ItemSection.appointment:
        return _firstNonEmpty(<String>[item.details, item.notes]);
      case ItemSection.edit:
        final List<String> parts = <String>[];
        if (item.date != null) parts.add('من ${AppDate.dateTime(item.date!)}');
        if (item.proposedDate != null) {
          parts.add('إلى ${AppDate.dateTime(item.proposedDate!)}');
        }
        if (item.reason.isNotEmpty) parts.add(item.reason);
        return parts.join(' · ');
      case ItemSection.toFinish:
        return _firstNonEmpty(<String>[item.details, item.notes]);
      case ItemSection.finished:
        return _firstNonEmpty(<String>[item.workDone, item.details, item.notes]);
      case ItemSection.needsTweaks:
        return _firstNonEmpty(<String>[item.requiredChanges, item.workDone, item.details]);
      case ItemSection.related:
        return _firstNonEmpty(<String>[item.reason, item.notes]);
    }
  }

  String _firstNonEmpty(List<String> values) {
    for (final String value in values) {
      if (value.trim().isNotEmpty) return value.trim();
    }
    return '';
  }
}

/// صف قابل للضغط.
class TappableItemRow extends StatelessWidget {
  const TappableItemRow({
    super.key,
    required this.item,
    required this.onTap,
    this.heroTag,
  });

  final AppItem item;
  final VoidCallback onTap;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    return Pressable(onTap: onTap, child: ItemRow(item: item, heroTag: heroTag));
  }
}
