import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// يضع التطبيق داخل إطار موبايل على شاشات الكمبيوتر، ويملأ الشاشة على الموبايل.
class AppFrame extends StatelessWidget {
  const AppFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool isDark = MediaQuery.of(context).platformBrightness == Brightness.dark;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Widget inner = DecoratedBox(
          decoration: BoxDecoration(gradient: AppTheme.backgroundGradient(isDark)),
          child: child,
        );

        if (constraints.maxWidth < 640) {
          return inner;
        }

        double height = constraints.maxHeight - 56;
        if (height > 920) height = 920;
        if (height < 320) height = 320;

        return Container(
          color: isDark ? const Color(0xFF06070B) : const Color(0xFFE6E9F2),
          alignment: Alignment.center,
          child: Container(
            width: 430,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(48),
              border: Border.all(
                color: isDark ? const Color(0xFF22262F) : const Color(0xFFC7CCDA),
                width: 11,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: isDark ? const Color(0x99000000) : const Color(0x33000000),
                  blurRadius: 44,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(37),
              child: inner,
            ),
          ),
        );
      },
    );
  }
}
