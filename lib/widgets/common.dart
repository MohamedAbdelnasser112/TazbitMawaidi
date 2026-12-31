import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'glass_card.dart';

/// رأس قسم داخل الصفحة.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.icon,
    this.count,
    this.trailing,
  });

  final String title;
  final IconData? icon;
  final int? count;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Icon(icon, size: 14, color: AppTheme.accent.solid),
          const SizedBox(width: 7),
        ],
        Text(
          title,
          style: AppTheme.style(
            isDark: isDark,
            size: 14,
            weight: FontWeight.w700,
          ),
        ),
        if (count != null) ...<Widget>[
          const SizedBox(width: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.cardStroke(isDark),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: AppTheme.style(
                isDark: isDark,
                size: 10,
                weight: FontWeight.w700,
                color: AppTheme.textSecondary(isDark),
              ),
            ),
          ),
        ],
        const Spacer(),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// حالة فراغ أنيقة.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionTitle,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionTitle;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 34, color: AppTheme.accent.a(0.65)),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTheme.style(isDark: isDark, size: 15, weight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTheme.style(
              isDark: isDark,
              size: 12,
              color: AppTheme.textSecondary(isDark),
              height: 1.5,
            ),
          ),
          if (actionTitle != null && onAction != null) ...<Widget>[
            const SizedBox(height: 14),
            PrimaryButton(label: actionTitle!, onTap: onAction!, expand: false),
          ],
        ],
      ),
    );
  }
}

/// زر أساسي بلون التطبيق، مع إمكانية تأكيد النجاح بعلامة صح.
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.expand = true,
    this.color,
    this.enabled = true,
    this.successFeedback = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool expand;
  final Tint? color;
  final bool enabled;

  /// يعرض علامة صح قصيرة مع اهتزاز نجاح قبل تنفيذ الضغط.
  final bool successFeedback;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _done = false;

  void _handleTap() {
    if (!widget.enabled) return;
    if (!widget.successFeedback) {
      widget.onTap();
      return;
    }
    if (_done) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _done = true;
    });
    Future<void>.delayed(const Duration(milliseconds: 430), () {
      if (!mounted) return;
      setState(() {
        _done = false;
      });
      widget.onTap();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Tint tint = widget.color ?? AppTheme.accent;
    return Opacity(
      opacity: widget.enabled ? 1.0 : 0.45,
      child: GestureDetector(
        onTap: _handleTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: widget.expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[tint.solid, tint.mix(0.22)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: tint.a(isDark ? 0.35 : 0.28),
                blurRadius: _done ? 6 : 14,
                offset: Offset(0, _done ? 2 : 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (widget.icon != null || widget.successFeedback) ...<Widget>[
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _done
                      ? const Icon(
                          Icons.check,
                          key: ValueKey<String>('done'),
                          size: 17,
                          color: Colors.white,
                        )
                      : Icon(
                          widget.icon,
                          key: const ValueKey<String>('idle'),
                          size: 15,
                          color: Colors.white,
                        ),
                ),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: Text(
                  _done ? 'تم' : widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.style(
                    isDark: isDark,
                    size: 13,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// زر ثانوي بحدود.
class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.cardFill(isDark),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppTheme.cardStroke(isDark), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 13, color: AppTheme.textSecondary(isDark)),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: AppTheme.style(
                isDark: isDark,
                size: 11,
                weight: FontWeight.w700,
                color: AppTheme.textSecondary(isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// زر عائم للإضافة.
class FloatingAddButton extends StatelessWidget {
  const FloatingAddButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: <Color>[AppTheme.accent.solid, AppTheme.accent.mix(0.28)],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppTheme.accent.a(isDark ? 0.45 : 0.38),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(color: const Color(0x38FFFFFF), width: 1),
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 26),
      ),
    );
  }
}

/// حقل نص عادي بتنسيق التطبيق.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.minLines,
    this.textInputAction,
    this.onChanged,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final int? minLines;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      maxLines: maxLines,
      minLines: minLines,
      autofocus: autofocus,
      textInputAction: textInputAction,
      onChanged: onChanged,
      style: AppTheme.style(isDark: isDark, size: 13, weight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTheme.style(
          isDark: isDark,
          size: 13,
          color: AppTheme.textTertiary(isDark),
        ),
        filled: true,
        fillColor: isDark ? const Color(0x14FFFFFF) : const Color(0x08000000),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppTheme.cardStroke(isDark), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppTheme.cardStroke(isDark), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppTheme.accent.a(0.7), width: 1.4),
        ),
      ),
    );
  }
}

/// أنواع رسائل التنبيه القصيرة.
enum ToastKind { info, success, warning, error }

class ToastMessage {
  const ToastMessage({required this.text, required this.kind, required this.id});

  final String text;
  final ToastKind kind;
  final int id;
}

/// رسالة قصيرة تظهر أعلى الشاشة وتختفي لوحدها.
class AppToast {
  const AppToast._();

  static final ValueNotifier<ToastMessage?> current = ValueNotifier<ToastMessage?>(null);

  static void show(String text, {ToastKind kind = ToastKind.info}) {
    current.value = ToastMessage(
      text: text,
      kind: kind,
      id: DateTime.now().microsecondsSinceEpoch,
    );
  }

  static void hide() {
    current.value = null;
  }
}

/// يستضيف الرسائل فوق كل الشاشات.
class ToastHost extends StatefulWidget {
  const ToastHost({super.key, required this.child});

  final Widget child;

  @override
  State<ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<ToastHost> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  ToastMessage? _message;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      reverseDuration: const Duration(milliseconds: 220),
    );
    AppToast.current.addListener(_onToast);
    final ToastMessage? initial = AppToast.current.value;
    if (initial != null) {
      _message = initial;
      _controller.value = 1;
      _startTimer();
    }
  }

  void _onToast() {
    final ToastMessage? value = AppToast.current.value;
    if (value == null) {
      _hide();
      return;
    }
    setState(() {
      _message = value;
    });
    _controller.forward(from: 0);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 2600), () {
      AppToast.hide();
    });
  }

  void _hide() {
    _timer?.cancel();
    final int? id = _message?.id;
    if (_controller.value == 0) {
      if (mounted) {
        setState(() {
          _message = null;
        });
      }
      return;
    }
    _controller.reverse().whenComplete(() {
      if (!mounted) return;
      if (_message?.id == id) {
        setState(() {
          _message = null;
        });
      }
    });
  }

  @override
  void dispose() {
    AppToast.current.removeListener(_onToast);
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ToastMessage? message = _message;
    return Stack(
      children: <Widget>[
        widget.child,
        if (message != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              minimum: const EdgeInsets.only(top: 8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (BuildContext context, Widget? built) {
                    final double t = Curves.easeOutCubic.transform(_controller.value);
                    return Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(0, (1 - t) * -26),
                        child: built,
                      ),
                    );
                  },
                  child: _ToastCard(message: message),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ToastCard extends StatelessWidget {
  const _ToastCard({required this.message});

  final ToastMessage message;

  Tint get _tint {
    switch (message.kind) {
      case ToastKind.info:
        return AppTheme.accent;
      case ToastKind.success:
        return const Tint(33, 179, 112);
      case ToastKind.warning:
        return const Tint(245, 158, 51);
      case ToastKind.error:
        return const Tint(239, 68, 68);
    }
  }

  Color get _color => _tint.solid;

  IconData get _icon {
    switch (message.kind) {
      case ToastKind.info:
        return Icons.info_outline;
      case ToastKind.success:
        return Icons.check_circle;
      case ToastKind.warning:
        return Icons.warning_amber;
      case ToastKind.error:
        return Icons.error_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xF21A1F2B) : const Color(0xFAFFFFFF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _tint.a(0.42), width: 1),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0x40000000),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: _tint.a(0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(_icon, size: 15, color: _color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message.text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.style(
                  isDark: isDark,
                  size: 12,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                AppToast.hide();
              },
              child: Padding(
                padding: const EdgeInsets.only(right: 2, left: 6),
                child: Icon(
                  Icons.close,
                  size: 14,
                  color: AppTheme.textTertiary(isDark),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


/// زر عائم زجاجي فوق المحتوى، بيتفتح لأكشنات صغيرة مكتوبة.
/// الفكرة من كبسولة الأدوات الزجاجية: الإضافة الأساسية و حواليها اختياراتها.
class GlassQuickAction {
  const GlassQuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

class GlassQuickAdd extends StatefulWidget {
  const GlassQuickAdd({super.key, required this.actions});

  final List<GlassQuickAction> actions;

  @override
  State<GlassQuickAdd> createState() => _GlassQuickAddState();
}

class _GlassQuickAddState extends State<GlassQuickAdd> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool multi = widget.actions.length > 1;

    return GlassSurface(
      radius: 30,
      blur: 18,
      padding: const EdgeInsets.all(5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: AlignmentDirectional.centerEnd,
            child: (_open && multi)
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (final GlassQuickAction action in widget.actions)
                        _chip(isDark, action),
                    ],
                  )
                : const SizedBox(width: 0, height: 48),
          ),
          Pressable(
            haptic: true,
            onTap: () {
              if (!multi) {
                widget.actions.first.onTap();
                return;
              }
              setState(() {
                _open = !_open;
              });
            },
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: <Color>[AppTheme.accent.solid, AppTheme.accent.mix(0.3)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                border: Border.all(color: const Color(0x38FFFFFF), width: 1),
              ),
              child: AnimatedRotation(
                turns: _open ? 0.125 : 0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: const Icon(Icons.add, color: Colors.white, size: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(bool isDark, GlassQuickAction action) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          setState(() {
            _open = false;
          });
          action.onTap();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: action.color.withAlpha(38),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: action.color.withAlpha(90), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(action.icon, size: 15, color: action.color),
              const SizedBox(width: 6),
              Text(
                action.label,
                style: AppTheme.style(
                  isDark: isDark,
                  size: 11,
                  weight: FontWeight.w700,
                  color: AppTheme.textPrimary(isDark),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
