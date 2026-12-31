import 'package:flutter/material.dart';

import '../models/item_enums.dart';
import 'item_detail_screen.dart';
import 'item_editor_screen.dart';
import 'section_list_screen.dart';

/// كل الانتقالات في مكان واحد.
class Routes {
  const Routes._();

  static void openSection(BuildContext context, ItemSection section) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext routeContext) => SectionListScreen(section: section),
      ),
    );
  }

  static void openItem(BuildContext context, String itemId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext routeContext) => ItemDetailScreen(itemId: itemId),
      ),
    );
  }

  static void openEditor(
    BuildContext context, {
    String? itemId,
    required ItemSection section,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext routeContext) => ItemEditorScreen(
          itemId: itemId,
          initialSection: section,
        ),
      ),
    );
  }
}
