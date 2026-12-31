import 'package:flutter/material.dart';

import '../models/item_enums.dart';
import 'item_detail_screen.dart';
import 'item_editor_screen.dart';
import 'section_list_screen.dart';

/// كل الانتقالات في مكان واحد، بانتقال موحد: ظهور + انزلاق خفيف من تحت.
class Routes {
  const Routes._();

  static Route<void> _page(Widget page) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 330),
      reverseTransitionDuration: const Duration(milliseconds: 190),
      pageBuilder: (BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation) {
        return page;
      },
      transitionsBuilder: (BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation, Widget child) {
        final Animation<double> curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.045),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  static void openSection(BuildContext context, ItemSection section) {
    Navigator.of(context).push(_page(SectionListScreen(section: section)));
  }

  static void openItem(BuildContext context, String itemId, {String? heroTag}) {
    Navigator.of(context).push(
      _page(ItemDetailScreen(itemId: itemId, heroTag: heroTag)),
    );
  }

  static void openEditor(
    BuildContext context, {
    String? itemId,
    required ItemSection section,
  }) {
    Navigator.of(context).push(
      _page(ItemEditorScreen(itemId: itemId, initialSection: section)),
    );
  }
}
