import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/item_enums.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import 'routes.dart';

class SectionsScreen extends StatefulWidget {
  const SectionsScreen({super.key, this.active = true});

  /// تصبح true عند فتح التاب، فتبدأ الحركة أول مرة فقط.
  final bool active;

  @override
  State<SectionsScreen> createState() => _SectionsScreenState();
}

class _SectionsScreenState extends State<SectionsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro;
  bool _played = false;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    );
    if (widget.active) {
      _played = true;
      _intro.forward();
    }
  }

  @override
  void didUpdateWidget(covariant SectionsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_played) {
      _played = true;
      _intro.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final AppStore store = AppStore.instance;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
        children: <Widget>[
          Stagger(
            controller: _intro,
            index: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < ItemSection.values.length; i++) ...<Widget>[
            Stagger(
              controller: _intro,
              index: i + 1,
              step: 0.08,
              child: _row(
                context,
                isDark,
                ItemSection.values[i],
                store.countIn(ItemSection.values[i]),
              ),
            ),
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
