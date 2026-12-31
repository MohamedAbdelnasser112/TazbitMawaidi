import 'dart:async';

import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/app_item.dart';
import '../models/item_enums.dart';
import '../theme/app_theme.dart';
import '../utils/live_activity.dart';
import '../widgets/glass_card.dart';
import 'all_items_screen.dart';
import 'dashboard_screen.dart';
import 'routes.dart';
import 'sections_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _TabSpec {
  const _TabSpec(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const List<_TabSpec> _tabs = <_TabSpec>[
    _TabSpec('الرئيسية', Icons.home),
    _TabSpec('الأقسام', Icons.grid_view),
    _TabSpec('كل العناصر', Icons.list_alt),
    _TabSpec('الإعدادات', Icons.settings),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (BuildContext context, Widget? child) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          // المحتوى بيمر من تحت الشريط، فالشريط الزجاجي بيعمل blur حقيقي.
          extendBody: true,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                const NextUpBar(),
                Expanded(
                  child: IndexedStack(
                    index: _index,
                    children: <Widget>[
                      const DashboardScreen(),
                      SectionsScreen(active: _index == 1),
                      AllItemsScreen(active: _index == 2),
                      const SettingsScreen(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _buildNavBar(context),
        );
      },
    );
  }

  Widget _buildNavBar(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26),
        child: GlassSurface(
          radius: 32,
          padding: const EdgeInsets.all(6),
          blur: 26,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double itemWidth = constraints.maxWidth / _tabs.length;
              return SizedBox(
                height: 52,
                child: Stack(
                  children: <Widget>[
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 340),
                      curve: Curves.easeOutCubic,
                      top: 0,
                      bottom: 0,
                      right: itemWidth * _index,
                      width: itemWidth,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0x335C9BFF)
                                : const Color(0x262A6BF2),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: isDark
                                  ? const Color(0x38FFFFFF)
                                  : const Color(0x1F000000),
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: <Widget>[
                        for (int i = 0; i < _tabs.length; i++)
                          Expanded(
                            child: _NavButton(
                              spec: _tabs[i],
                              selected: _index == i,
                              onTap: () {
                                setState(() {
                                  _index = i;
                                });
                              },
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  final _TabSpec spec;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color color = selected ? AppTheme.accent.mix(0.25) : AppTheme.textTertiary(isDark);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AnimatedScale(
            scale: selected ? 1.12 : 1.0,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutBack,
            child: Icon(spec.icon, size: 19, color: color),
          ),
          const SizedBox(height: 3),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 240),
            style: AppTheme.style(
              isDark: isDark,
              size: 9,
              weight: selected ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
            child: Text(spec.label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

/// شريط حي يعرض أقرب موعد مع عدّاد تنازلي بيتحدّث لوحده.
/// على الويب جوه إطار الموبايل بياخد شكل الجزيرة العلوية.
class NextUpBar extends StatefulWidget {
  const NextUpBar({super.key});

  @override
  State<NextUpBar> createState() => _NextUpBarState();
}

class _NextUpBarState extends State<NextUpBar> with WidgetsBindingObserver {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AppStore.instance.addListener(_syncIsland);
    _ticker = Timer.periodic(const Duration(seconds: 20), (Timer timer) {
      if (!mounted) return;
      setState(() {});
      _syncIsland();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncIsland());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    AppStore.instance.removeListener(_syncIsland);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      LiveActivity.ensureRunning(AppStore.instance.items);
    }
  }

  /// بيمشي الجزيرة الديناميكية مع أقرب موعد (iOS بس، وباقي المنصات بتتجاهله).
  void _syncIsland() {
    LiveActivity.sync(AppStore.instance.items);
  }

  AppItem? _pick(List<AppItem> items) {
    AppItem? best;
    DateTime? bestDate;
    for (final AppItem item in items) {
      if (item.section == ItemSection.finished) continue;
      if (item.status == ItemStatus.done || item.status == ItemStatus.canceled) {
        continue;
      }
      final DateTime? target = item.effectiveDate;
      if (target == null) continue;
      if (bestDate == null || target.isBefore(bestDate)) {
        best = item;
        bestDate = target;
      }
    }
    if (best == null || bestDate == null) return null;
    // يظهر فقط لو الموعد خلال ٢٤ ساعة أو فات وقته.
    if (bestDate.difference(DateTime.now()) > const Duration(hours: 24)) {
      return null;
    }
    return best;
  }

  String _countdown(DateTime target) {
    final Duration diff = target.difference(DateTime.now());
    if (diff.isNegative) {
      final Duration late = diff.abs();
      if (late.inMinutes < 60) return 'متأخر ${late.inMinutes} د';
      if (late.inHours < 24) return 'متأخر ${late.inHours} س';
      return 'متأخر ${late.inDays} يوم';
    }
    if (diff.inMinutes < 1) return 'بعد أقل من دقيقة';
    if (diff.inMinutes < 60) return 'بعد ${diff.inMinutes} د';
    if (diff.inHours < 24) {
      final int minutes = diff.inMinutes % 60;
      if (minutes == 0) return 'بعد ${diff.inHours} س';
      return 'بعد ${diff.inHours} س ${minutes} د';
    }
    return 'بعد ${diff.inDays} يوم';
  }

  @override
  Widget build(BuildContext context) {
    final AppItem? item = _pick(AppStore.instance.items);
    if (item == null) return const SizedBox(height: 6);

    final DateTime target = item.effectiveDate ?? DateTime.now();
    final String label = _countdown(target);
    final bool late = target.isBefore(DateTime.now());

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6, left: 16, right: 16),
      child: Center(
        child: GestureDetector(
          onTap: () {
            Routes.openItem(context, item.id, heroTag: 'nextup-${item.id}');
          },
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xEB0B0E16),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: late ? const Color(0x66EF4444) : const Color(0x2EFFFFFF),
                width: 1,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: item.section.tint.a(0.34),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Hero(
                  tag: 'nextup-${item.id}',
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: item.section.tint.a(0.28),
                    ),
                    child: Icon(item.section.icon, size: 13, color: item.section.color),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    item.title.isEmpty ? 'بدون اسم' : item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFF2F4FA),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: late ? const Color(0x33EF4444) : const Color(0x265C9BFF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: late ? const Color(0xFFFF8A8A) : const Color(0xFF9CC2FF),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
