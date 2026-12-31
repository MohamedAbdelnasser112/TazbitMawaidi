import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// بطاقة زجاجية موحدة لكل الشاشات.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = 16,
    this.radius = AppTheme.cardRadius,
    this.tint,
  });

  final Widget child;
  final double padding;
  final double radius;
  final Tint? tint;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppTheme.cardFill(isDark),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: tint == null ? AppTheme.cardStroke(isDark) : tint!.a(isDark ? 0.24 : 0.16),
          width: 1,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: isDark ? AppTheme.darkShadow : AppTheme.lightShadow,
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// تغليف يضيف إحساس الضغط بدون استخدام ink effects.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.985,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool value) {
    if (_down == value) return;
    setState(() {
      _down = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null
          ? null
          : (TapDownDetails details) {
              _set(true);
            },
      onTapUp: widget.onTap == null
          ? null
          : (TapUpDetails details) {
              _set(false);
            },
      onTapCancel: widget.onTap == null
          ? null
          : () {
              _set(false);
            },
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
