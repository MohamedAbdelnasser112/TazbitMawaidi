import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/app_item.dart';
import '../models/item_enums.dart';
import '../widgets/common.dart';

/// تحكّم في الـ Live Activity: شاشة القفل والجزيرة الديناميكية.
///
/// بيشتغل على iOS 16.2 أو أحدث بس. على الويب وويندوز الدالة بترجع فوراً
/// من غير أي أثر، فمفيش أي مكتبة خارجية ولا تغيير في السلوك الحالي.
class LiveActivity {
  LiveActivity._();

  static const MethodChannel _channel = MethodChannel('tazbit/live_activity');

  /// أي عنصر ليه تاريخ خلال الأسبوع الجاي بيعرض الجزيرة، مش ٢٤ ساعة بس.
  /// النافذة الضيقة كانت بتخلي الجزيرة تختفي أكتر الوقت.
  static const Duration _window = Duration(days: 7);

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
      // منكررش المحاولة كل ٢٠ ثانية، بس بنقول للمستخدم مرة واحدة
      // عشان يعرف إن فيه مشكلة بدل ما يفضل يستنى جزيرة مش هتيجي.
      debugPrint('Live Activity مش متاحة: ${error.code} ${error.message}');
      _reportOnce('الجزيرة مش بتفتح: ${error.code}');
      _lastSignature = signature;
    } on MissingPluginException {
      _reportOnce('الجزيرة مش مربوطة في البناء ده');
      _lastSignature = signature;
    } finally {
      _busy = false;
    }
  }

  /// بتتأكد إن فيه جزيرة شغالة فعلاً، وبعدها بتزامن.
  /// iOS بيقفل الـ Live Activity لوحده بعد شوية، فمش كفاية نتذكر آخر حالة.
  static Future<void> ensureRunning(List<AppItem> items) async {
    if (!isSupported) return;
    try {
      final int? alive = await _channel.invokeMethod<int>('count');
      if (alive == null || alive == 0) _lastSignature = null;
    } on PlatformException {
      _lastSignature = null;
    } on MissingPluginException {
      return;
    }
    await sync(items);
  }

  static bool _reported = false;

  static void _reportOnce(String message) {
    if (_reported) return;
    _reported = true;
    AppToast.show(message, kind: ToastKind.warning);
  }

  /// تجربة من الإعدادات: بتفتح جزيرة تجريبية ٦ دقايق وترجّع نتيجة واضحة،
  /// عشان نعرف بالظبط إيه اللي بيمنعها على الجهاز.
  static Future<String> test() async {
    if (!isSupported) return 'الجزيرة بتشتغل على الآيفون بس';
    final DateTime now = DateTime.now();
    try {
      final String? id = await _channel.invokeMethod<String>('start', <String, dynamic>{
        'title': 'تجربة الجزيرة الديناميكية',
        'section': 'تجربة',
        'start': now.millisecondsSinceEpoch,
        'due': now.add(const Duration(minutes: 6)).millisecondsSinceEpoch,
        'overdue': false,
      });
      // نرجّع المزامنة العادية في أول دورة بعد كده.
      _lastSignature = null;
      return id == null ? 'اتفتحت' : 'اتفتحت بنجاح';
    } on PlatformException catch (error) {
      return 'فشلت: ${error.code} - ${error.message ?? ''}';
    } on MissingPluginException {
      return 'الجسر مش متسجل جوه التطبيق';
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
