import 'item_enums.dart';

/// تعديل واحد مطلوب داخل قسم "خلصان بس محتاج تظبيطات".
class TweakCheck {
  TweakCheck({
    required this.id,
    required this.title,
    this.isDone = false,
    required this.createdAt,
  });

  final String id;
  String title;
  bool isDone;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'isDone': isDone,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static TweakCheck fromJson(Map<String, dynamic> json) {
    return TweakCheck(
      id: _str(json['id']),
      title: _str(json['title']),
      isDone: json['isDone'] == true,
      createdAt: _date(json['createdAt']) ?? DateTime.now(),
    );
  }
}

/// سجل حركة: ماذا حدث للعنصر ومتى.
class LogEntry {
  LogEntry({
    required this.id,
    required this.text,
    required this.date,
    this.fromSection,
    this.toSection,
  });

  final String id;
  final String text;
  final DateTime date;
  final ItemSection? fromSection;
  final ItemSection? toSection;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'text': text,
      'date': date.toIso8601String(),
      'from': fromSection?.name,
      'to': toSection?.name,
    };
  }

  static LogEntry fromJson(Map<String, dynamic> json) {
    return LogEntry(
      id: _str(json['id']),
      text: _str(json['text']),
      date: _date(json['date']) ?? DateTime.now(),
      fromSection: json['from'] == null
          ? null
          : enumFromName(ItemSection.values, _strOrNull(json['from']), ItemSection.appointment),
      toSection: json['to'] == null
          ? null
          : enumFromName(ItemSection.values, _strOrNull(json['to']), ItemSection.appointment),
    );
  }
}

/// العنصر الأساسي: موعد أو مهمة أو عمل.
class AppItem {
  AppItem({
    required this.id,
    this.title = '',
    this.details = '',
    this.notes = '',
    this.section = ItemSection.appointment,
    this.priority = ItemPriority.normal,
    this.status = ItemStatus.planned,
    this.date,
    this.proposedDate,
    this.resumeDate,
    this.reason = '',
    this.requiredChanges = '',
    this.workDone = '',
    this.notificationsEnabled = true,
    this.reminderOffsetMinutes = 30,
    required this.createdAt,
    required this.lastUpdated,
    List<TweakCheck>? tweakChecks,
    List<LogEntry>? log,
  })  : tweakChecks = tweakChecks ?? <TweakCheck>[],
        log = log ?? <LogEntry>[];

  final String id;

  String title;
  String details;
  String notes;

  ItemSection section;
  ItemPriority priority;
  ItemStatus status;

  /// التاريخ الأساسي حسب القسم:
  /// مواعيد = تاريخ ووقت الموعد، تعديل = الموعد الأصلي،
  /// محتاج يخلص = آخر موعد، خلصان/تظبيطات = تاريخ الانتهاء، متعلق = تاريخ التعليق.
  DateTime? date;

  /// الموعد الجديد المقترح (قسم تعديل ميعاد).
  DateTime? proposedDate;

  /// موعد استئناف العمل (قسم شغل متعلق).
  DateTime? resumeDate;

  String reason;
  String requiredChanges;
  String workDone;

  bool notificationsEnabled;
  int reminderOffsetMinutes;

  final DateTime createdAt;
  DateTime lastUpdated;

  final List<TweakCheck> tweakChecks;
  final List<LogEntry> log;

  // MARK: - خصائص محسوبة

  DateTime? get effectiveDate {
    if (section == ItemSection.edit) return proposedDate ?? date;
    if (section == ItemSection.related) return resumeDate ?? date;
    return date;
  }

  bool get isOverdue {
    final DateTime? target = effectiveDate;
    if (target == null) return false;
    if (section == ItemSection.finished ||
        status == ItemStatus.done ||
        status == ItemStatus.canceled) {
      return false;
    }
    return target.isBefore(DateTime.now());
  }

  bool get isDueToday {
    final DateTime? target = date;
    if (target == null) return false;
    final DateTime now = DateTime.now();
    return target.year == now.year && target.month == now.month && target.day == now.day;
  }

  bool get isUpcoming {
    final DateTime? target = effectiveDate;
    if (target == null) return false;
    if (section == ItemSection.finished ||
        status == ItemStatus.done ||
        status == ItemStatus.canceled) {
      return false;
    }
    final DateTime now = DateTime.now();
    final DateTime startOfToday = DateTime(now.year, now.month, now.day);
    return !target.isBefore(startOfToday);
  }

  int get completedTweakCount {
    int total = 0;
    for (final TweakCheck check in tweakChecks) {
      if (check.isDone) total++;
    }
    return total;
  }

  double get tweakProgress {
    if (tweakChecks.isEmpty) return 0;
    return completedTweakCount / tweakChecks.length;
  }

  bool get allTweaksDone =>
      tweakChecks.isNotEmpty && completedTweakCount == tweakChecks.length;

  /// التنبيه مطلوب فعلاً لهذا العنصر.
  bool get wantsReminder {
    if (!notificationsEnabled) return false;
    if (section == ItemSection.finished) return false;
    if (status == ItemStatus.done || status == ItemStatus.canceled) return false;
    return effectiveDate != null;
  }

  /// لحظة التنبيه.
  DateTime? get reminderTime {
    final DateTime? target = effectiveDate;
    if (target == null) return null;
    return target.subtract(Duration(minutes: reminderOffsetMinutes));
  }

  /// تنبيه فات وقته والعنصر لسه مخلصش.
  bool get reminderDue {
    if (!wantsReminder) return false;
    final DateTime? at = reminderTime;
    if (at == null) return false;
    return at.isBefore(DateTime.now());
  }

  void addLog(String text, {ItemSection? from, ItemSection? to}) {
    log.add(LogEntry(
      id: 'log-${DateTime.now().microsecondsSinceEpoch}',
      text: text,
      date: DateTime.now(),
      fromSection: from,
      toSection: to,
    ));
    lastUpdated = DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'details': details,
      'notes': notes,
      'section': section.name,
      'priority': priority.name,
      'status': status.name,
      'date': date?.toIso8601String(),
      'proposedDate': proposedDate?.toIso8601String(),
      'resumeDate': resumeDate?.toIso8601String(),
      'reason': reason,
      'requiredChanges': requiredChanges,
      'workDone': workDone,
      'notificationsEnabled': notificationsEnabled,
      'reminderOffsetMinutes': reminderOffsetMinutes,
      'createdAt': createdAt.toIso8601String(),
      'lastUpdated': lastUpdated.toIso8601String(),
      'tweaks': tweakChecks.map((TweakCheck e) => e.toJson()).toList(),
      'log': log.map((LogEntry e) => e.toJson()).toList(),
    };
  }

  static AppItem fromJson(Map<String, dynamic> json) {
    final List<TweakCheck> checks = <TweakCheck>[];
    final dynamic rawChecks = json['tweaks'];
    if (rawChecks is List) {
      for (final dynamic entry in rawChecks) {
        if (entry is Map) {
          checks.add(TweakCheck.fromJson(Map<String, dynamic>.from(entry)));
        }
      }
    }

    final List<LogEntry> entries = <LogEntry>[];
    final dynamic rawLog = json['log'];
    if (rawLog is List) {
      for (final dynamic entry in rawLog) {
        if (entry is Map) {
          entries.add(LogEntry.fromJson(Map<String, dynamic>.from(entry)));
        }
      }
    }

    final int offset = json['reminderOffsetMinutes'] is int
        ? json['reminderOffsetMinutes'] as int
        : 30;

    return AppItem(
      id: _str(json['id']),
      title: _str(json['title']),
      details: _str(json['details']),
      notes: _str(json['notes']),
      section: enumFromName(ItemSection.values, _strOrNull(json['section']), ItemSection.appointment),
      priority: enumFromName(ItemPriority.values, _strOrNull(json['priority']), ItemPriority.normal),
      status: enumFromName(ItemStatus.values, _strOrNull(json['status']), ItemStatus.planned),
      date: _date(json['date']),
      proposedDate: _date(json['proposedDate']),
      resumeDate: _date(json['resumeDate']),
      reason: _str(json['reason']),
      requiredChanges: _str(json['requiredChanges']),
      workDone: _str(json['workDone']),
      notificationsEnabled: json['notificationsEnabled'] != false,
      reminderOffsetMinutes: offset,
      createdAt: _date(json['createdAt']) ?? DateTime.now(),
      lastUpdated: _date(json['lastUpdated']) ?? DateTime.now(),
      tweakChecks: checks,
      log: entries,
    );
  }
}

String _str(dynamic value) => value is String ? value : '';

String? _strOrNull(dynamic value) => value is String ? value : null;

DateTime? _date(dynamic value) {
  if (value is String) return DateTime.tryParse(value);
  return null;
}
