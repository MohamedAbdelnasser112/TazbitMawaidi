import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../theme/app_theme.dart';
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
          body: IndexedStack(
            index: _index,
            children: const <Widget>[
              DashboardScreen(),
              SectionsScreen(),
              AllItemsScreen(),
              SettingsScreen(),
            ],
          ),
          bottomNavigationBar: _buildNavBar(context),
        );
      },
    );
  }

  Widget _buildNavBar(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xF20D1018) : const Color(0xF2FFFFFF),
        border: Border(
          top: BorderSide(color: AppTheme.cardStroke(isDark), width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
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
    final Color color = selected ? AppTheme.accent.solid : AppTheme.textTertiary(isDark);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: selected ? AppTheme.accent.a(isDark ? 0.18 : 0.12) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(spec.icon, size: 19, color: color),
          ),
          const SizedBox(height: 4),
          Text(
            spec.label,
            style: AppTheme.style(
              isDark: isDark,
              size: 9,
              weight: selected ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
