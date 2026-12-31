import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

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

/// زر أساسي بلون التطبيق.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.expand = true,
    this.color,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool expand;
  final Tint? color;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Tint tint = color ?? AppTheme.accent;
    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          width: expand ? double.infinity : null,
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
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 15, color: Colors.white),
                const SizedBox(width: 7),
              ],
              Text(
                label,
                style: AppTheme.style(
                  isDark: isDark,
                  size: 13,
                  weight: FontWeight.w700,
                  color: Colors.white,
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
