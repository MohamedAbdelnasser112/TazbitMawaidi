import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/app_item.dart';
import '../models/item_enums.dart';
import '../theme/app_theme.dart';
import '../utils/app_date.dart';
import '../widgets/common.dart';
import '../widgets/glass_card.dart';

class ItemEditorScreen extends StatefulWidget {
  const ItemEditorScreen({
    super.key,
    this.itemId,
    required this.initialSection,
  });

  final String? itemId;
  final ItemSection initialSection;

  @override
  State<ItemEditorScreen> createState() => _ItemEditorScreenState();
}

class _ItemEditorScreenState extends State<ItemEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _detailsController;
  late final TextEditingController _notesController;
  late final TextEditingController _reasonController;
  late final TextEditingController _changesController;
  late final TextEditingController _workDoneController;

  late ItemSection _section;
  late ItemPriority _priority;
  late ItemStatus _status;
  late DateTime _date;
  late DateTime _proposedDate;
  late DateTime _resumeDate;
  late bool _hasResumeDate;
  late bool _notificationsEnabled;
  late int _reminderOffset;

  @override
  void initState() {
    super.initState();

    final AppItem? existing = widget.itemId == null
        ? null
        : AppStore.instance.byId(widget.itemId!);

    final DateTime now = DateTime.now();
    final DateTime defaultProposed = now.add(const Duration(days: 1));

    _titleController = TextEditingController(text: existing?.title ?? '');
    _detailsController = TextEditingController(text: existing?.details ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _reasonController = TextEditingController(text: existing?.reason ?? '');
    _changesController = TextEditingController(text: existing?.requiredChanges ?? '');
    _workDoneController = TextEditingController(text: existing?.workDone ?? '');

    _section = existing?.section ?? widget.initialSection;
    _priority = existing?.priority ?? ItemPriority.normal;
    _status = existing?.status ?? _defaultStatus(_section);
    _date = existing?.date ?? now;
    _proposedDate = existing?.proposedDate ?? defaultProposed;
    _resumeDate = existing?.resumeDate ?? defaultProposed;
    _hasResumeDate = existing?.resumeDate != null;
    _notificationsEnabled = existing?.notificationsEnabled ?? true;
    final int storedOffset = existing?.reminderOffsetMinutes ??
        AppStore.instance.defaultReminderOffset;
    _reminderOffset = ReminderOptions.minutes.contains(storedOffset)
        ? storedOffset
        : 30;
  }

  ItemStatus _defaultStatus(ItemSection section) {
    switch (section) {
      case ItemSection.finished:
        return ItemStatus.done;
      case ItemSection.needsTweaks:
        return ItemStatus.needsReview;
      case ItemSection.related:
        return ItemStatus.paused;
      default:
        return ItemStatus.planned;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _detailsController.dispose();
    _notesController.dispose();
    _reasonController.dispose();
    _changesController.dispose();
    _workDoneController.dispose();
    super.dispose();
  }

  bool get _isEditing => widget.itemId != null;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(_isEditing ? 'تعديل العنصر' : 'عنصر جديد'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'إلغاء',
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        actions: <Widget>[
          TextButton(
            onPressed: _save,
            child: Text(
              'حفظ',
              style: AppTheme.style(
                isDark: isDark,
                size: 13,
                weight: FontWeight.w700,
                color: AppTheme.accent.solid,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 40),
        children: <Widget>[
          _block(
            title: 'البيانات الأساسية',
            icon: Icons.info_outline,
            children: <Widget>[
              AppTextField(controller: _titleController, hint: 'اسم العنصر'),
              const SizedBox(height: 10),
              _pickerRow<ItemSection>(
                isDark: isDark,
                label: 'القسم',
                value: _section,
                values: ItemSection.values,
                titleOf: (ItemSection s) => s.title,
                onChanged: (ItemSection value) {
                  setState(() {
                    _section = value;
                  });
                },
              ),
              _pickerRow<ItemPriority>(
                isDark: isDark,
                label: 'الأولوية',
                value: _priority,
                values: ItemPriority.values,
                titleOf: (ItemPriority p) => p.title,
                onChanged: (ItemPriority value) {
                  setState(() {
                    _priority = value;
                  });
                },
              ),
              _pickerRow<ItemStatus>(
                isDark: isDark,
                label: 'الحالة',
                value: _status,
                values: ItemStatus.values,
                titleOf: (ItemStatus s) => s.title,
                onChanged: (ItemStatus value) {
                  setState(() {
                    _status = value;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          _block(
            title: 'التواريخ',
            icon: Icons.calendar_month,
            children: _dateFields(isDark),
          ),
          const SizedBox(height: 14),
          _block(
            title: 'المحتوى',
            icon: Icons.notes,
            children: <Widget>[
              AppTextField(
                controller: _detailsController,
                hint: 'الوصف أو التفاصيل',
                maxLines: 5,
                minLines: 3,
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: _notesController,
                hint: 'ملاحظات إضافية',
                maxLines: 3,
                minLines: 2,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _block(
            title: 'تفاصيل القسم',
            icon: _section.icon,
            children: _sectionFields(isDark),
          ),
          const SizedBox(height: 14),
          _block(
            title: 'التنبيه',
            icon: Icons.notifications_active,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'تنبيه قبل الموعد',
                      style: AppTheme.style(
                        isDark: isDark,
                        size: 12,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Switch(
                    value: _notificationsEnabled,
                    onChanged: (bool value) {
                      setState(() {
                        _notificationsEnabled = value;
                      });
                    },
                  ),
                ],
              ),
              if (_notificationsEnabled)
                _pickerRow<int>(
                  isDark: isDark,
                  label: 'وقت التنبيه',
                  value: _reminderOffset,
                  values: ReminderOptions.minutes,
                  titleOf: (int m) => ReminderOptions.label(m),
                  onChanged: (int value) {
                    setState(() {
                      _reminderOffset = value;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: _isEditing ? 'حفظ التعديلات' : 'إضافة العنصر',
            icon: Icons.check,
            successFeedback: true,
            onTap: _save,
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'التنبيهات في النسخة الويب تظهر كتنبيهات داخل التطبيق.',
              textAlign: TextAlign.center,
              style: AppTheme.style(
                isDark: isDark,
                size: 10,
                color: AppTheme.textTertiary(isDark),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // MARK: - مكونات

  Widget _block({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassCard(
      padding: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(title: title, icon: icon),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _pickerRow<T>({
    required bool isDark,
    required String label,
    required T value,
    required List<T> values,
    required String Function(T) titleOf,
    required ValueChanged<T> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: AppTheme.style(
              isDark: isDark,
              size: 11,
              weight: FontWeight.w500,
              color: AppTheme.textSecondary(isDark),
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0x14FFFFFF) : const Color(0x08000000),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.cardStroke(isDark), width: 1),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                value: value,
                isExpanded: true,
                isDense: true,
                dropdownColor: isDark ? const Color(0xFF1B1F2A) : Colors.white,
                style: AppTheme.style(isDark: isDark, size: 12, weight: FontWeight.w700),
                items: <DropdownMenuItem<T>>[
                  for (final T item in values)
                    DropdownMenuItem<T>(
                      value: item,
                      child: Text(titleOf(item), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (T? selected) {
                  if (selected == null) return;
                  onChanged(selected);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _dateFields(bool isDark) {
    final List<Widget> rows = <Widget>[];

    switch (_section) {
      case ItemSection.appointment:
        rows.add(_dateRow(isDark, 'تاريخ ووقت الموعد', _date,
            (DateTime value) => _date = value));
        break;
      case ItemSection.edit:
        rows.add(_dateRow(isDark, 'الموعد الأصلي', _date,
            (DateTime value) => _date = value));
        rows.add(_dateRow(isDark, 'الموعد الجديد', _proposedDate,
            (DateTime value) => _proposedDate = value));
        break;
      case ItemSection.toFinish:
        rows.add(_dateRow(isDark, 'آخر موعد للتسليم', _date,
            (DateTime value) => _date = value));
        break;
      case ItemSection.finished:
        rows.add(_dateRow(isDark, 'تاريخ الانتهاء', _date,
            (DateTime value) => _date = value));
        break;
      case ItemSection.needsTweaks:
        rows.add(_dateRow(isDark, 'تاريخ الانتهاء', _date,
            (DateTime value) => _date = value));
        break;
      case ItemSection.related:
        rows.add(_dateRow(isDark, 'تاريخ التعليق', _date,
            (DateTime value) => _date = value));
        rows.add(Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'محدد موعد للاستئناف',
                style: AppTheme.style(
                  isDark: isDark,
                  size: 12,
                  weight: FontWeight.w500,
                ),
              ),
            ),
            Switch(
              value: _hasResumeDate,
              onChanged: (bool value) {
                setState(() {
                  _hasResumeDate = value;
                });
              },
            ),
          ],
        ));
        if (_hasResumeDate) {
          rows.add(_dateRow(isDark, 'موعد الاستئناف', _resumeDate,
              (DateTime value) => _resumeDate = value));
        }
        break;
    }

    return rows;
  }

  Widget _dateRow(
    bool isDark,
    String label,
    DateTime current,
    void Function(DateTime) assign,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: AppTheme.style(
              isDark: isDark,
              size: 12,
              weight: FontWeight.w500,
              color: AppTheme.textSecondary(isDark),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Expanded(
                child: _dateChip(
                  isDark,
                  Icons.calendar_month,
                  AppDate.long(current),
                  () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: current,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked == null) return;
                    setState(() {
                      assign(DateTime(
                        picked.year,
                        picked.month,
                        picked.day,
                        current.hour,
                        current.minute,
                      ));
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _dateChip(
                  isDark,
                  Icons.schedule,
                  AppDate.time(current),
                  () async {
                    final TimeOfDay? picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
                    );
                    if (picked == null) return;
                    setState(() {
                      assign(DateTime(
                        current.year,
                        current.month,
                        current.day,
                        picked.hour,
                        picked.minute,
                      ));
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dateChip(bool isDark, IconData icon, String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0x14FFFFFF) : const Color(0x08000000),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.cardStroke(isDark), width: 1),
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 13, color: AppTheme.accent.solid),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.style(
                  isDark: isDark,
                  size: 11,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _sectionFields(bool isDark) {
    switch (_section) {
      case ItemSection.appointment:
        return <Widget>[
          Text(
            'المواعيد بتاخد الاسم والتاريخ والوقت والوصف والملاحظات.',
            style: AppTheme.style(
              isDark: isDark,
              size: 11,
              color: AppTheme.textTertiary(isDark),
              height: 1.5,
            ),
          ),
        ];
      case ItemSection.edit:
        return <Widget>[
          AppTextField(
            controller: _reasonController,
            hint: 'سبب التعديل',
            maxLines: 4,
            minLines: 2,
          ),
        ];
      case ItemSection.toFinish:
        return <Widget>[
          Text(
            'المهمة بتاخد آخر موعد وأولوية، ولما تخلص انقلها لقسم التظبيطات أو شغل خلصان.',
            style: AppTheme.style(
              isDark: isDark,
              size: 11,
              color: AppTheme.textTertiary(isDark),
              height: 1.5,
            ),
          ),
        ];
      case ItemSection.finished:
        return <Widget>[
          AppTextField(
            controller: _workDoneController,
            hint: 'تفاصيل العمل اللي تم',
            maxLines: 4,
            minLines: 2,
          ),
        ];
      case ItemSection.needsTweaks:
        return <Widget>[
          AppTextField(
            controller: _workDoneController,
            hint: 'وصف العمل اللي تم',
            maxLines: 4,
            minLines: 2,
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller: _changesController,
            hint: 'التعديلات المطلوبة (كل تعديل في سطر)',
            maxLines: 6,
            minLines: 3,
          ),
          const SizedBox(height: 6),
          Text(
            'كل سطر هيتحول لتعديل منفصل تقدر تعلّمه كمنجز من صفحة التفاصيل.',
            style: AppTheme.style(
              isDark: isDark,
              size: 10,
              color: AppTheme.textTertiary(isDark),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller: _reasonController,
            hint: 'سبب الحاجة للتعديل',
            maxLines: 3,
            minLines: 2,
          ),
        ];
      case ItemSection.related:
        return <Widget>[
          AppTextField(
            controller: _reasonController,
            hint: 'سبب التعليق',
            maxLines: 4,
            minLines: 2,
          ),
        ];
    }
  }

  // MARK: - الحفظ

  void _save() {
    final String title = _titleController.text.trim();
    if (title.isEmpty) {
      AppToast.show('اكتب اسم العنصر الأول', kind: ToastKind.warning);
      return;
    }

    final AppStore store = AppStore.instance;
    final AppItem? existing =
        widget.itemId == null ? null : store.byId(widget.itemId!);
    final bool isNew = existing == null;

    final AppItem target;
    if (existing != null) {
      target = existing;
    } else {
      target = AppItem(
        id: store.newId(),
        createdAt: DateTime.now(),
        lastUpdated: DateTime.now(),
      );
    }

    final ItemSection previousSection = target.section;

    target.title = title;
    target.details = _detailsController.text.trim();
    target.notes = _notesController.text.trim();
    target.priority = _priority;
    target.status = _status;
    target.date = _date;
    target.reason = _reasonController.text.trim();
    target.requiredChanges = _changesController.text.trim();
    target.workDone = _workDoneController.text.trim();
    target.notificationsEnabled = _notificationsEnabled;
    target.reminderOffsetMinutes = _reminderOffset;

    if (_section == ItemSection.edit) {
      target.proposedDate = _proposedDate;
    } else {
      target.proposedDate = null;
    }

    if (_section == ItemSection.related) {
      target.resumeDate = _hasResumeDate ? _resumeDate : null;
    } else {
      target.resumeDate = null;
    }

    if (_section != previousSection) {
      target.section = _section;
      target.addLog(
        'تم النقل من ${previousSection.title} إلى ${_section.title}',
        from: previousSection,
        to: _section,
      );
    }

    if (_section == ItemSection.needsTweaks) {
      _syncChecks(target);
    }

    if (isNew) {
      target.addLog('تمت الإضافة في ${_section.title}');
      store.add(target);
    } else {
      target.addLog('تم تحديث البيانات');
      store.update(target);
    }

    AppToast.show(
      isNew ? 'تمت الإضافة في ${_section.title}' : 'تم تحديث البيانات',
      kind: ToastKind.success,
    );
    Navigator.of(context).pop();
  }

  void _syncChecks(AppItem item) {
    final List<String> lines = _changesController.text
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList();

    final Set<String> existing = <String>{};
    for (final TweakCheck check in item.tweakChecks) {
      existing.add(check.title);
    }

    for (final String line in lines) {
      if (!existing.contains(line)) {
        item.tweakChecks.add(TweakCheck(
          id: 'check-${DateTime.now().microsecondsSinceEpoch}-${item.tweakChecks.length}',
          title: line,
          createdAt: DateTime.now(),
        ));
        existing.add(line);
      }
    }
  }
}
