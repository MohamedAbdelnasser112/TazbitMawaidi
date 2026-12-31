import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_item.dart';
import '../models/item_enums.dart';

/// مخزن البيانات: قائمة واحدة في الذاكرة تُحفظ في المتصفح بعد كل تغيير.
class AppStore extends ChangeNotifier {
  AppStore._();

  static final AppStore instance = AppStore._();

  static const String _itemsKey = 'tazbit_items_v1';
  static const String _offsetKey = 'tazbit_default_offset_v1';
  static const String _themeKey = 'tazbit_theme_mode_v1';

  /// وضع الوضع الداكن/الفاتح، مستقل عن باقي البيانات حتى لا يعيد بناء التطبيق كله.
  final ValueNotifier<ThemeMode> themeMode = ValueNotifier<ThemeMode>(ThemeMode.system);

  static ThemeMode modeFromIndex(int index) {
    if (index == 1) return ThemeMode.light;
    if (index == 2) return ThemeMode.dark;
    return ThemeMode.system;
  }

  static int indexFromMode(ThemeMode mode) {
    if (mode == ThemeMode.light) return 1;
    if (mode == ThemeMode.dark) return 2;
    return 0;
  }

  final List<AppItem> items = <AppItem>[];

  int defaultReminderOffset = 30;

  bool isLoaded = false;

  int _idCounter = 0;

  String newId() {
    _idCounter++;
    return 'item-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  // MARK: - التحميل والحفظ

  Future<void> load() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(_itemsKey);
      if (raw != null && raw.isNotEmpty) {
        final dynamic decoded = jsonDecode(raw);
        if (decoded is List) {
          items.clear();
          for (final dynamic entry in decoded) {
            if (entry is Map) {
              items.add(AppItem.fromJson(Map<String, dynamic>.from(entry)));
            }
          }
        }
      }
      final int? offset = prefs.getInt(_offsetKey);
      if (offset != null) {
        defaultReminderOffset = offset;
      }
      themeMode.value = modeFromIndex(prefs.getInt(_themeKey) ?? 0);
    } catch (error) {
      debugPrint('تعذر تحميل البيانات: $error');
    }
    isLoaded = true;
    notifyListeners();
  }

  Future<void> persist() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> data =
          items.map((AppItem item) => item.toJson()).toList();
      await prefs.setString(_itemsKey, jsonEncode(data));
      await prefs.setInt(_offsetKey, defaultReminderOffset);
      await prefs.setInt(_themeKey, indexFromMode(themeMode.value));
    } catch (error) {
      debugPrint('تعذر حفظ البيانات: $error');
    }
  }

  // MARK: - قراءة

  List<AppItem> itemsIn(ItemSection section) {
    return items.where((AppItem item) => item.section == section).toList();
  }

  int countIn(ItemSection section) {
    int total = 0;
    for (final AppItem item in items) {
      if (item.section == section) total++;
    }
    return total;
  }

  AppItem? byId(String id) {
    for (final AppItem item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<AppItem> get overdueItems {
    final List<AppItem> result = items.where((AppItem item) => item.isOverdue).toList();
    result.sort((AppItem a, AppItem b) {
      final DateTime da = a.effectiveDate ?? DateTime(1900);
      final DateTime db = b.effectiveDate ?? DateTime(1900);
      return da.compareTo(db);
    });
    return result;
  }

  List<AppItem> get dueReminders {
    final List<AppItem> result = items.where((AppItem item) => item.reminderDue).toList();
    result.sort((AppItem a, AppItem b) {
      final DateTime da = a.reminderTime ?? DateTime(1900);
      final DateTime db = b.reminderTime ?? DateTime(1900);
      return da.compareTo(db);
    });
    return result;
  }

  // MARK: - كتابة

  Future<void> add(AppItem item) async {
    items.add(item);
    notifyListeners();
    await persist();
  }

  Future<void> update(AppItem item) async {
    final int index = items.indexWhere((AppItem e) => e.id == item.id);
    if (index >= 0) {
      items[index] = item;
    } else {
      items.add(item);
    }
    item.lastUpdated = DateTime.now();
    notifyListeners();
    await persist();
  }

  Future<void> remove(String id) async {
    items.removeWhere((AppItem item) => item.id == id);
    notifyListeners();
    await persist();
  }

  Future<void> moveTo(AppItem item, ItemSection target) async {
    final ItemSection from = item.section;
    if (from == target) return;

    item.section = target;

    switch (target) {
      case ItemSection.finished:
        item.status = ItemStatus.done;
        item.date ??= DateTime.now();
        break;
      case ItemSection.toFinish:
        if (item.status == ItemStatus.done) {
          item.status = ItemStatus.inProgress;
        }
        break;
      case ItemSection.related:
        if (item.status != ItemStatus.canceled) {
          item.status = ItemStatus.paused;
        }
        break;
      case ItemSection.needsTweaks:
        item.status = ItemStatus.needsReview;
        break;
      case ItemSection.appointment:
      case ItemSection.edit:
        if (item.status == ItemStatus.done) {
          item.status = ItemStatus.planned;
        }
        break;
    }

    item.addLog('تم النقل من ${from.title} إلى ${target.title}', from: from, to: target);
    notifyListeners();
    await persist();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (themeMode.value == mode) return;
    themeMode.value = mode;
    notifyListeners();
    await persist();
  }

  Future<void> setDefaultOffset(int minutes) async {
    defaultReminderOffset = minutes;
    notifyListeners();
    await persist();
  }

  /// نسخة JSON كاملة من كل البيانات.
  String exportJson() {
    final List<Map<String, dynamic>> data =
        items.map((AppItem item) => item.toJson()).toList();
    final Map<String, dynamic> root = <String, dynamic>{
      'app': 'تظبيط مواعيدي',
      'exportedAt': DateTime.now().toIso8601String(),
      'count': data.length,
      'items': data,
    };
    return const JsonEncoder.withIndent('  ').convert(root);
  }
}
