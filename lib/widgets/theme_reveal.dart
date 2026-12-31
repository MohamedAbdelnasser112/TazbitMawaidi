import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// كشف دائري بياخد الشاشة كلها عند تبديل المظهر.
///
/// بنصوّر الشكل الحالي، نحطه فوق كل حاجة، وبعدين نفتح دايرة من مكان الضغط
/// تبان من وراها الشاشة الجديدة. لو التصوير مش متاح (ريندرر ويب قديم)
/// بنكمل بتبديل المظهر العادي بدل ما الحركة كلها تفشل.
class ThemeReveal {
  ThemeReveal._();

  /// لازم الـ RepaintBoundary حوالين محتوى التطبيق يستعمل المفتاح ده.
  static final GlobalKey boundaryKey = GlobalKey();

  /// بتتقرأ في MaterialApp عشان المظهر يتغيّر فوراً تحت الصورة،
  /// مش بتبديل تدريجي بيبان من تحت الدايرة.
  static bool active = false;

  static bool _busy = false;

  static Future<void> run({
    required BuildContext context,
    required Offset globalOrigin,
    required VoidCallback apply,
  }) async {
    if (_busy) {
      // لمسة تانية أثناء الكشف: بدّل فوراً بدل ما اللمسة تضيع.
      apply();
      return;
    }

    final RenderObject? object = boundaryKey.currentContext?.findRenderObject();
    if (object is! RenderRepaintBoundary) {
      apply();
      return;
    }

    _busy = true;
    ui.Image? snapshot;
    double ratio = 2;
    try {
      ratio = MediaQuery.of(context).devicePixelRatio;
      if (ratio.isNaN || ratio <= 0) ratio = 2;
      if (ratio > 3) ratio = 3;
      snapshot = await object.toImage(pixelRatio: ratio);
    } catch (_) {
      snapshot = null;
    }

    if (snapshot == null) {
      // مفيش تصوير على الريندرر ده: تبديل عادي.
      _busy = false;
      apply();
      return;
    }

    final Offset local = object.globalToLocal(globalOrigin);
    final Size size = object.size;
    final OverlayState? overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      snapshot.dispose();
      _busy = false;
      apply();
      return;
    }

    active = true;
    apply();

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext _) {
        return Positioned.fill(
          child: _RevealLayer(
            image: snapshot!,
            scale: ratio,
            size: size,
            origin: local,
            onDone: () {
              if (entry.mounted) entry.remove();
              final ui.Image done = snapshot!;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                done.dispose();
              });
              active = false;
              _busy = false;
            },
          ),
        );
      },
    );
    overlay.insert(entry);
  }
}

class _RevealLayer extends StatefulWidget {
  const _RevealLayer({
    required this.image,
    required this.scale,
    required this.size,
    required this.origin,
    required this.onDone,
  });

  final ui.Image image;
  final double scale;
  final Size size;
  final Offset origin;
  final VoidCallback onDone;

  @override
  State<_RevealLayer> createState() => _RevealLayerState();
}

class _RevealLayerState extends State<_RevealLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 540),
    );
    _c.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) widget.onDone();
    });
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double get _maxRadius {
    final double w = widget.size.width;
    final double h = widget.size.height;
    final double dx =
        widget.origin.dx > w / 2 ? widget.origin.dx : w - widget.origin.dx;
    final double dy =
        widget.origin.dy > h / 2 ? widget.origin.dy : h - widget.origin.dy;
    final double r = math.sqrt(dx * dx + dy * dy);
    return r > 0 ? r : 1;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (BuildContext context, Widget? _) {
        final double t = Curves.easeOutCubic.transform(_c.value);
        final double radius = _maxRadius * t + 0.001;
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            ClipPath(
              clipper: _HoleClipper(center: widget.origin, radius: radius),
              child: RawImage(
                image: widget.image,
                scale: widget.scale,
                width: widget.size.width,
                height: widget.size.height,
                fit: BoxFit.fill,
              ),
            ),
            IgnorePointer(
              child: CustomPaint(
                painter: _RingPainter(
                  center: widget.origin,
                  radius: radius,
                  progress: t,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// بتقص كل حاجة ما عدا الدايرة اللي بتكبر.
class _HoleClipper extends CustomClipper<Path> {
  const _HoleClipper({required this.center, required this.radius});

  final Offset center;
  final double radius;

  @override
  Path getClip(Size size) {
    final Path full = Path()..addRect(Offset.zero & size);
    final Path hole = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    return Path.combine(PathOperation.difference, full, hole);
  }

  @override
  bool shouldReclip(_HoleClipper old) =>
      old.radius != radius || old.center != center;
}

/// حلقة رقيقة على حرف الدايرة، بتخفت وهي بتكبر.
class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.center,
    required this.radius,
    required this.progress,
  });

  final Offset center;
  final double radius;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final double alpha = 0.5 * (1 - progress);
    if (alpha <= 0.01) return;
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 + 3 * (1 - progress)
      ..color = const Color(0xFFFFFFFF).withAlpha((alpha * 255).round());
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.radius != radius || old.progress != progress;
}
