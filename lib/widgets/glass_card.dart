import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

/// سطح زجاجي حقيقي: تعتيم ما خلفه + لمعة على الحافة.
/// يُستخدم بعدد قليل فقط لأن الـ blur مكلف في الرسم.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 34,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    this.blur = 22,
  });

  final Widget child;
  final double radius;
  final EdgeInsets padding;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: isDark ? const Color(0x33FFFFFF) : const Color(0x24000000),
              width: 1,
            ),
            // التدرج يحمل لون الزجاج ولمعة الحافة معاً (لا يمكن الجمع بين color و gradient).
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: isDark
                  ? const <Color>[Color(0xC2151A24), Color(0x9E0E121A)]
                  : const <Color>[Color(0xE6FFFFFF), Color(0xC2FFFFFF)],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// يحرّك عنصراً للداخل (ظهور + انزلاق) بتأخير متدرج حسب ترتيبه.
/// يعتمد على متحكم واحد في الشاشة، فلا يتكرر الأنيميشن عند كل بناء.
///
/// ولو العنصر اتبني بعد ما حركة الشاشة خلصت — يعني ظهر أثناء التمرير —
/// بياخد حركة دخول قصيرة خاصة بيه بدل ما يظهر فجأة.
class Stagger extends StatefulWidget {
  const Stagger({
    super.key,
    required this.controller,
    required this.index,
    required this.child,
    this.step = 0.07,
    this.span = 0.5,
    this.offset = 18,
  });

  final AnimationController controller;
  final int index;
  final Widget child;

  /// نسبة من عمر المتحكم بين كل عنصر والذي يليه.
  final double step;

  /// طول حركة العنصر الواحد كنسبة من عمر المتحكم.
  final double span;

  /// مقدار الانزلاق لأسفل بالبكسل قبل الظهور.
  final double offset;

  @override
  State<Stagger> createState() => _StaggerState();
}

class _StaggerState extends State<Stagger> with SingleTickerProviderStateMixin {
  late final AnimationController _reveal;
  bool _deferred = false;

  @override
  void initState() {
    super.initState();
    _reveal = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    if (widget.controller.value >= 0.999) {
      _deferred = true;
      _reveal.forward();
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  Widget _lift(double eased, Widget child) {
    return Opacity(
      opacity: eased,
      child: Transform.translate(
        offset: Offset(0, (1 - eased) * widget.offset),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_deferred) {
      return AnimatedBuilder(
        animation: _reveal,
        builder: (BuildContext context, Widget? built) {
          return _lift(Curves.easeOutCubic.transform(_reveal.value), built!);
        },
        child: widget.child,
      );
    }

    double start = widget.index * widget.step;
    final double lastStart = 1 - widget.span;
    if (lastStart > 0 && start > lastStart) start = lastStart;
    if (start < 0) start = 0;

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (BuildContext context, Widget? built) {
        final double raw = (widget.controller.value - start) / widget.span;
        double value = raw;
        if (value < 0) value = 0;
        if (value > 1) value = 1;
        return _lift(Curves.easeOutCubic.transform(value), built!);
      },
      child: widget.child,
    );
  }
}

/// تغليف يضيف إحساس الضغط بدون استخدام ink effects.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.965,
    this.onLongPressStart,
    this.haptic = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  /// الضغط المطوّل: يستقبل موضع الإصبع على الشاشة.
  final void Function(Offset globalPosition)? onLongPressStart;

  /// اهتزاز خفيف عند اللمس.
  final bool haptic;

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
              if (widget.haptic) HapticFeedback.lightImpact();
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
      onLongPressStart: widget.onLongPressStart == null
          ? null
          : (LongPressStartDetails details) {
              if (widget.haptic) HapticFeedback.mediumImpact();
              _set(false);
              widget.onLongPressStart!(details.globalPosition);
            },
      child: AnimatedScale(
        scale: _down ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
