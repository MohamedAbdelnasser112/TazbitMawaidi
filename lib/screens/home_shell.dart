import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import 'all_items_screen.dart';
import 'dashboard_screen.dart';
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
          body: IndexedStack(
            index: _index,
            children: <Widget>[
              const DashboardScreen(),
              SectionsScreen(active: _index == 1),
              AllItemsScreen(active: _index == 2),
              const SettingsScreen(),
            ],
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
