import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// الأقسام الستة الأساسية.
enum ItemSection {
  appointment,
  edit,
  toFinish,
  finished,
  needsTweaks,
  related,
}

extension ItemSectionX on ItemSection {
  String get title {
    switch (this) {
      case ItemSection.appointment:
        return 'المواعيد';
      case ItemSection.edit:
        return 'تعديل ميعاد';
      case ItemSection.toFinish:
        return 'شغل محتاج يخلص';
      case ItemSection.finished:
        return 'شغل خلصان';
      case ItemSection.needsTweaks:
        return 'خلصان بس محتاج تظبيطات';
      case ItemSection.related:
        return 'شغل متعلق';
    }
  }

  String get shortTitle {
    switch (this) {
      case ItemSection.appointment:
        return 'مواعيد';
      case ItemSection.edit:
        return 'تعديل';
      case ItemSection.toFinish:
        return 'محتاج يخلص';
      case ItemSection.finished:
        return 'خلصان';
      case ItemSection.needsTweaks:
        return 'تظبيطات';
      case ItemSection.related:
        return 'معلّق';
    }
  }

  String get subtitle {
    switch (this) {
      case ItemSection.appointment:
        return 'كل مواعيدك القادمة';
      case ItemSection.edit:
        return 'مواعيد محتاجة تغيير';
      case ItemSection.toFinish:
        return 'مهام لسه ما خلصتش';
      case ItemSection.finished:
        return 'شغل تم بالكامل';
      case ItemSection.needsTweaks:
        return 'تم بس محتاج مراجعة';
      case ItemSection.related:
        return 'شغل متوقف مؤقتاً';
    }
  }

  IconData get icon {
    switch (this) {
      case ItemSection.appointment:
        return Icons.event_note;
      case ItemSection.edit:
        return Icons.edit_calendar;
      case ItemSection.toFinish:
        return Icons.checklist;
      case ItemSection.finished:
        return Icons.verified;
      case ItemSection.needsTweaks:
        return Icons.auto_fix_high;
      case ItemSection.related:
        return Icons.pause_circle_filled;
    }
  }

  Tint get tint {
    switch (this) {
      case ItemSection.appointment:
        return const Tint(51, 130, 245);
      case ItemSection.edit:
        return const Tint(245, 158, 51);
      case ItemSection.toFinish:
        return const Tint(115, 92, 240);
      case ItemSection.finished:
        return const Tint(33, 179, 112);
      case ItemSection.needsTweaks:
        return const Tint(235, 89, 128);
      case ItemSection.related:
        return const Tint(89, 128, 153);
    }
  }

  Color get color => tint.solid;

  /// القسم التالي المنطقي عند إتمام العمل.
  ItemSection? get nextStep {
    switch (this) {
      case ItemSection.appointment:
        return ItemSection.finished;
      case ItemSection.edit:
        return ItemSection.appointment;
      case ItemSection.toFinish:
        return ItemSection.needsTweaks;
      case ItemSection.finished:
        return null;
      case ItemSection.needsTweaks:
        return ItemSection.finished;
      case ItemSection.related:
        return ItemSection.toFinish;
    }
  }

  String get nextStepTitle {
    switch (this) {
      case ItemSection.appointment:
        return 'علّم كمنتهي';
      case ItemSection.edit:
        return 'تم التعديل';
      case ItemSection.toFinish:
        return 'الشغل خلص';
      case ItemSection.finished:
        return '';
      case ItemSection.needsTweaks:
        return 'التظبيطات خلصت';
      case ItemSection.related:
        return 'استئناف الشغل';
    }
  }
}

/// أولوية العنصر.
enum ItemPriority { low, normal, high, urgent }

extension ItemPriorityX on ItemPriority {
  String get title {
    switch (this) {
      case ItemPriority.low:
        return 'منخفضة';
      case ItemPriority.normal:
        return 'عادية';
      case ItemPriority.high:
        return 'مهمة';
      case ItemPriority.urgent:
        return 'عاجلة';
    }
  }

  IconData get icon {
    switch (this) {
      case ItemPriority.low:
        return Icons.arrow_downward;
      case ItemPriority.normal:
        return Icons.remove;
      case ItemPriority.high:
        return Icons.arrow_upward;
      case ItemPriority.urgent:
        return Icons.priority_high;
    }
  }

  Tint get tint {
    switch (this) {
      case ItemPriority.low:
        return const Tint(89, 140, 166);
      case ItemPriority.normal:
        return const Tint(77, 128, 217);
      case ItemPriority.high:
        return const Tint(240, 153, 41);
      case ItemPriority.urgent:
        return const Tint(230, 66, 77);
    }
  }

  Color get color => tint.solid;

  /// ترتيب الأولوية من الأعلى للأقل.
  int get rank {
    switch (this) {
      case ItemPriority.urgent:
        return 0;
      case ItemPriority.high:
        return 1;
      case ItemPriority.normal:
        return 2;
      case ItemPriority.low:
        return 3;
    }
  }
}

/// حالة العنصر داخل قسمه.
enum ItemStatus { planned, inProgress, done, needsReview, paused, canceled }

extension ItemStatusX on ItemStatus {
  String get title {
    switch (this) {
      case ItemStatus.planned:
        return 'مجدول';
      case ItemStatus.inProgress:
        return 'جاري التنفيذ';
      case ItemStatus.done:
        return 'تم';
      case ItemStatus.needsReview:
        return 'محتاج مراجعة';
      case ItemStatus.paused:
        return 'معلّق';
      case ItemStatus.canceled:
        return 'ملغي';
    }
  }

  Tint get tint {
    switch (this) {
      case ItemStatus.planned:
        return const Tint(77, 128, 217);
      case ItemStatus.inProgress:
        return const Tint(115, 92, 240);
      case ItemStatus.done:
        return const Tint(33, 179, 112);
      case ItemStatus.needsReview:
        return const Tint(235, 140, 51);
      case ItemStatus.paused:
        return const Tint(140, 148, 158);
      case ItemStatus.canceled:
        return const Tint(217, 77, 84);
    }
  }

  Color get color => tint.solid;
}

/// طرق الترتيب المتاحة في القوائم.
enum SortMode { newest, oldest, dateSoon, dateLate, priority, title }

extension SortModeX on SortMode {
  String get title {
    switch (this) {
      case SortMode.newest:
        return 'الأحدث إضافة';
      case SortMode.oldest:
        return 'الأقدم إضافة';
      case SortMode.dateSoon:
        return 'التاريخ الأقرب';
      case SortMode.dateLate:
        return 'التاريخ الأبعد';
      case SortMode.priority:
        return 'الأولوية';
      case SortMode.title:
        return 'الاسم';
    }
  }

  IconData get icon {
    switch (this) {
      case SortMode.newest:
        return Icons.arrow_downward;
      case SortMode.oldest:
        return Icons.arrow_upward;
      case SortMode.dateSoon:
        return Icons.schedule;
      case SortMode.dateLate:
        return Icons.calendar_month;
      case SortMode.priority:
        return Icons.flag;
      case SortMode.title:
        return Icons.sort_by_alpha;
    }
  }
}

/// تحويل آمن بين النص والقيمة.
T enumFromName<T extends Enum>(List<T> values, String? name, T fallback) {
  if (name == null) return fallback;
  for (final T value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}
