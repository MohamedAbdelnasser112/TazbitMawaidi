import 'package:flutter/material.dart';

import '../models/item_enums.dart';
import '../theme/app_theme.dart';

/// بطاقة ملخص لقسم واحد في الواجهة الرئيسية.
class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.section, required this.count});

  final ItemSection section;
  final int count;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppTheme.cardFill(isDark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: section.tint.a(isDark ? 0.24 : 0.16),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[section.color, section.tint.mix(0.30)],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(section.icon, size: 15, color: Colors.white),
              ),
              const Spacer(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.45),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  '$count',
                  key: ValueKey<int>(count),
                  style: AppTheme.style(
                    isDark: isDark,
                    size: 22,
                    weight: FontWeight.w700,
                    color: count == 0 ? AppTheme.textTertiary(isDark) : section.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            section.shortTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.style(isDark: isDark, size: 12, weight: FontWeight.w700),
          ),
          const SizedBox(height: 1),
          Text(
            section.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.style(
              isDark: isDark,
              size: 9,
              color: AppTheme.textTertiary(isDark),
            ),
          ),
        ],
      ),
    );
  }
}

/// إحصائية صغيرة داخل بطاقة التركيز.
class MiniStat extends StatelessWidget {
  const MiniStat({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
        decoration: BoxDecoration(
          color: AppTheme.cardFill(isDark),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.cardStroke(isDark), width: 1),
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 7),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  value,
                  style: AppTheme.style(isDark: isDark, size: 15, weight: FontWeight.w700),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.style(
                    isDark: isDark,
                    size: 9,
                    color: AppTheme.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
