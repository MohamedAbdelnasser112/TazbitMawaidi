import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/item_enums.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import 'routes.dart';

class SectionsScreen extends StatelessWidget {
  const SectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final AppStore store = AppStore.instance;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
        children: <Widget>[
          Text(
            'الأقسام',
            style: AppTheme.style(isDark: isDark, size: 24, weight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            'كل قسم بيجمع نوع مختلف من شغلك',
            style: AppTheme.style(
              isDark: isDark,
              size: 12,
              color: AppTheme.textSecondary(isDark),
            ),
          ),
          const SizedBox(height: 16),
          for (final ItemSection section in ItemSection.values) ...<Widget>[
            _row(context, isDark, section, store.countIn(section)),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, bool isDark, ItemSection section, int count) {
    return Pressable(
      onTap: () {
        Routes.openSection(context, section);
      },
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppTheme.cardFill(isDark),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.cardStroke(isDark), width: 1),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[section.color, section.tint.mix(0.30)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(section.icon, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    section.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.style(
                      isDark: isDark,
                      size: 14,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    section.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.style(
                      isDark: isDark,
                      size: 11,
                      color: AppTheme.textSecondary(isDark),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$count',
              style: AppTheme.style(
                isDark: isDark,
                size: 17,
                weight: FontWeight.w700,
                color: count == 0 ? AppTheme.textTertiary(isDark) : section.color,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_left, size: 18, color: AppTheme.textTertiary(isDark)),
          ],
        ),
      ),
    );
  }
}
