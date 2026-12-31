import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/app_item.dart';
import '../models/item_enums.dart';

/// تحكّم في الـ Live Activity: شاشة القفل والجزيرة الديناميكية.
///
/// بيشتغل على iOS 16.2 أو أحدث بس. على الويب وويندوز الدالة بترجع فوراً
/// من غير أي أثر، فمفيش أي مكتبة خارجية ولا تغيير في السلوك الحالي.
class LiveActivity {
  LiveActivity._();

  static const MethodChannel _channel = MethodChannel('tazbit/live_activity');

  /// نفس نافذة شريط "الجاي" في الرئيسية: خلال ٢٤ ساعة أو متأخر.
  static const Duration _window = Duration(hours: 24);

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static String? _lastSignature;
  static bool _busy = false;

  /// أقرب عنصر لسه محتاج يتعمل، بنفس قواعد الشريط العلوي.
  static AppItem? nearest(List<AppItem> items) {
    AppItem? best;
    DateTime? bestDate;
    for (final AppItem item in items) {
      if (item.section == ItemSection.finished) continue;
      if (item.status == ItemStatus.done || item.status == ItemStatus.canceled) {
        continue;
      }
      final DateTime? target = item.effectiveDate;
      if (target == null) continue;
      if (bestDate == null || target.isBefore(bestDate)) {
        best = item;
        bestDate = target;
      }
    }
    if (best == null || bestDate == null) return null;
    if (bestDate.difference(DateTime.now()) > _window) return null;
    return best;
  }

  /// بيزامن الجزيرة مع حالة البيانات. بيتنادى بعد أي تغيير أو كل فترة.
  static Future<void> sync(List<AppItem> items) async {
    if (!isSupported) return;

    final AppItem? item = nearest(items);
    if (item == null) {
      await clear();
      return;
    }

    final DateTime target = item.effectiveDate!;
    final String title = item.title.trim().isEmpty ? 'بدون عنوان' : item.title.trim();
    final String signature =
        '${item.id}|$title|${item.section.name}|${target.millisecondsSinceEpoch}';
    if (signature == _lastSignature || _busy) return;

    _busy = true;
    try {
      await _channel.invokeMethod<String>('start', <String, dynamic>{
        'title': title,
        'section': item.section.shortTitle,
        'start': item.createdAt.millisecondsSinceEpoch,
        'due': target.millisecondsSinceEpoch,
        'overdue': item.isOverdue,
      });
      _lastSignature = signature;
    } on PlatformException catch (error) {
      // الجزيرة مقفولة من الإعدادات أو الجهاز مش داعم: منكررش كل ٢٠ ثانية.
      debugPrint('Live Activity مش متاحة: ${error.code} ${error.message}');
      _lastSignature = signature;
    } on MissingPluginException {
      _lastSignature = signature;
    } finally {
      _busy = false;
    }
  }

  /// بيقفل الجزيرة (مفيش حاجة جاية، أو المستخدم مسح كل حاجة).
  static Future<void> clear() async {
    if (!isSupported) return;
    if (_lastSignature == null) return;
    _lastSignature = null;
    try {
      await _channel.invokeMethod<void>('end');
    } on PlatformException catch (error) {
      debugPrint('تعذر قفل الـ Live Activity: ${error.message}');
    } on MissingPluginException {
      // مش متاح على النسخة دي، تمام.
    }
  }
}
