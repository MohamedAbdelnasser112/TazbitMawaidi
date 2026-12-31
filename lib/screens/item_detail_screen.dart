import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/app_item.dart';
import '../models/item_enums.dart';
import '../theme/app_theme.dart';
import '../utils/app_date.dart';
import '../widgets/badges.dart';
import '../widgets/common.dart';
import '../widgets/glass_card.dart';
import 'routes.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key, required this.itemId, this.heroTag});

  final String itemId;

  /// نفس وسم أيقونة الصف، ليكمل الكارت رحلته إلى هذه الصفحة.
  final String? heroTag;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _checkController = TextEditingController();

  late final AnimationController _intro;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    );
    _intro.forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    _checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (BuildContext context, Widget? child) {
        final AppItem? item = AppStore.instance.byId(widget.itemId);
        if (item == null) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(),
            body: const Center(child: Text('العنصر اتحذف')),
          );
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text('تفاصيل العنصر'),
            actions: <Widget>[
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'تعديل',
                onPressed: () {
                  Routes.openEditor(context, itemId: item.id, section: item.section);
                },
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                tooltip: 'المزيد',
                onSelected: (String value) {
                  _handleMenu(context, item, value);
                },
                itemBuilder: (BuildContext menuContext) {
                  return <PopupMenuEntry<String>>[
                    for (final ItemSection section in ItemSection.values)
                      if (section != item.section)
                        PopupMenuItem<String>(
                          value: 'move:${section.name}',
                          child: Row(
                            children: <Widget>[
                              Icon(section.icon, size: 15, color: section.color),
                              const SizedBox(width: 9),
                              Text(
                                'نقل إلى ${section.title}',
                                style: AppTheme.style(
                                  isDark: isDark,
                                  size: 12,
                                  weight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                    const PopupMenuDivider(),
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.delete_outline,
                            size: 15,
                            color: Color(0xFFEF4444),
                          ),
                          const SizedBox(width: 9),
                          Text(
                            'حذف العنصر',
                            style: AppTheme.style(
                              isDark: isDark,
                              size: 12,
                              weight: FontWeight.w500,
                              color: const Color(0xFFEF4444),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 40),
            children: <Widget>[
              // البطاقة العلوية تظهر فوراً لأن أيقونتها تهبط إليها بحركة Hero.
              _hero(context, isDark, item),
              const SizedBox(height: 14),
              Stagger(controller: _intro, index: 0, child: _details(context, isDark, item)),
              if (item.section == ItemSection.needsTweaks) ...<Widget>[
                const SizedBox(height: 14),
                Stagger(controller: _intro, index: 1, child: _tweaks(context, isDark, item)),
              ],
              const SizedBox(height: 14),
              Stagger(controller: _intro, index: 2, child: _reminder(context, isDark, item)),
              if (item.log.isNotEmpty) ...<Widget>[
                const SizedBox(height: 14),
                Stagger(controller: _intro, index: 3, child: _log(context, isDark, item)),
              ],
              const SizedBox(height: 16),
              Stagger(controller: _intro, index: 4, child: _footer(isDark, item)),
            ],
          ),
        );
      },
    );
  }

  // MARK: - البطاقة العلوية

  Widget _hero(BuildContext context, bool isDark, AppItem item) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[item.section.color, item.section.tint.mix(0.18)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: item.section.tint.a(0.32),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0x38FFFFFF),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(item.section.icon, size: 10, color: Colors.white),
                    const SizedBox(width: 5),
                    Text(
                      item.section.title,
                      style: AppTheme.style(
                        isDark: isDark,
                        size: 10,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (item.priority == ItemPriority.high ||
                  item.priority == ItemPriority.urgent)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0x38FFFFFF),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    item.priority.title,
                    style: AppTheme.style(
                      isDark: isDark,
                      size: 10,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _heroIcon(item),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  item.title.isEmpty ? 'بدون اسم' : item.title,
                  style: AppTheme.style(
                    isDark: isDark,
                    size: 21,
                    weight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          if (item.effectiveDate != null) ...<Widget>[
            const SizedBox(height: 9),
            Row(
              children: <Widget>[
                const Icon(Icons.calendar_today, size: 12, color: Color(0xE6FFFFFF)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${AppDate.full(item.effectiveDate!)} · ${AppDate.time(item.effectiveDate!)}',
                    style: AppTheme.style(
                      isDark: isDark,
                      size: 12,
                      weight: FontWeight.w500,
                      color: const Color(0xE6FFFFFF),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _heroIcon(AppItem item) {
    final Widget bubble = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0x2EFFFFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x38FFFFFF), width: 1),
      ),
      child: Icon(item.section.icon, size: 19, color: Colors.white),
    );
    if (widget.heroTag == null) return bubble;
    return Hero(tag: widget.heroTag!, child: bubble);
  }

  // MARK: - التفاصيل

  Widget _details(BuildContext context, bool isDark, AppItem item) {
    final List<Widget> rows = <Widget>[];

    if (item.section == ItemSection.edit) {
      if (item.date != null) {
        rows.add(InfoRow(
          label: 'الموعد الأصلي',
          value: AppDate.dateTime(item.date!),
          icon: Icons.calendar_today,
        ));
      }
      if (item.proposedDate != null) {
        rows.add(InfoRow(
          label: 'الموعد الجديد',
          value: AppDate.dateTime(item.proposedDate!),
          icon: Icons.event_available,
          valueColor: ItemSection.edit.color,
        ));
      }
    } else if (item.section == ItemSection.related) {
      if (item.date != null) {
        rows.add(InfoRow(
          label: 'تاريخ التعليق',
          value: AppDate.full(item.date!),
          icon: Icons.pause_circle_outline,
        ));
      }
      if (item.resumeDate != null) {
        rows.add(InfoRow(
          label: 'استئناف العمل',
          value: AppDate.dateTime(item.resumeDate!),
          icon: Icons.play_circle_filled,
          valueColor: ItemSection.related.color,
        ));
      }
    } else if (item.date != null) {
      String label = 'التاريخ';
      if (item.section == ItemSection.toFinish) label = 'آخر موعد';
      if (item.section == ItemSection.finished) label = 'تاريخ الانتهاء';
      if (item.section == ItemSection.needsTweaks) label = 'تاريخ الانتهاء';
      rows.add(InfoRow(
        label: label,
        value: AppDate.dateTime(item.date!),
        icon: Icons.schedule,
        valueColor: item.isOverdue ? const Color(0xFFEF4444) : null,
      ));
    }

    rows.add(_pillRow(isDark, 'الحالة', StatusPill(status: item.status)));
    rows.add(_pillRow(isDark, 'الأولوية', PriorityPill(priority: item.priority)));

    final List<Widget> blocks = <Widget>[];

    void addBlock(String title, String value, IconData icon) {
      if (value.trim().isEmpty) return;
      blocks.add(Padding(
        padding: const EdgeInsets.only(top: 9),
        child: _textBlock(isDark, title, value.trim(), icon),
      ));
    }

    addBlock('الوصف', item.details, Icons.notes);
    addBlock('العمل اللي تم', item.workDone, Icons.handyman);
    addBlock('التعديلات المطلوبة', item.requiredChanges, Icons.build_circle);
    addBlock('سبب التعديل', item.reason, Icons.help_outline);
    addBlock('ملاحظات', item.notes, Icons.description);

    return GlassCard(
      padding: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(title: 'التفاصيل', icon: Icons.description),
          const SizedBox(height: 6),
          for (final Widget row in rows) row,
          ...blocks,
        ],
      ),
    );
  }

  Widget _pillRow(bool isDark, String label, Widget pill) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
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
          const Spacer(),
          pill,
        ],
      ),
    );
  }

  Widget _textBlock(bool isDark, String title, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 12, color: AppTheme.accent.solid),
            const SizedBox(width: 6),
            Text(
              title,
              style: AppTheme.style(
                isDark: isDark,
                size: 11,
                weight: FontWeight.w700,
                color: AppTheme.textSecondary(isDark),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.cardStroke(isDark),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            value,
            style: AppTheme.style(isDark: isDark, size: 12, weight: FontWeight.w500, height: 1.6),
          ),
        ),
      ],
    );
  }

  // MARK: - التظبيطات

  Widget _tweaks(BuildContext context, bool isDark, AppItem item) {
    final List<TweakCheck> checks = List<TweakCheck>.from(item.tweakChecks);
    checks.sort((TweakCheck a, TweakCheck b) => a.createdAt.compareTo(b.createdAt));

    return GlassCard(
      padding: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(
            title: 'التعديلات',
            icon: Icons.checklist,
            count: item.tweakChecks.length,
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: item.tweakProgress,
              minHeight: 6,
              backgroundColor: AppTheme.cardStroke(isDark),
              valueColor: AlwaysStoppedAnimation<Color>(ItemSection.needsTweaks.color),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${item.completedTweakCount} من ${item.tweakChecks.length} خلصوا',
            style: AppTheme.style(
              isDark: isDark,
              size: 10,
              color: AppTheme.textTertiary(isDark),
            ),
          ),
          const SizedBox(height: 8),
          if (checks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'مفيش تعديلات مضافة. أضف أول تعديل من تحت.',
                style: AppTheme.style(
                  isDark: isDark,
                  size: 11,
                  color: AppTheme.textTertiary(isDark),
                ),
              ),
            )
          else
            for (final TweakCheck check in checks) _checkRow(isDark, item, check),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: AppTextField(
                  controller: _checkController,
                  hint: 'أضف تعديل جديد',
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  _addCheck(item);
                },
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: ItemSection.needsTweaks.tint.a(isDark ? 0.20 : 0.14),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.add,
                    color: ItemSection.needsTweaks.color,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          if (item.allTweaksDone) ...<Widget>[
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'كل التعديلات خلصت، انقله لشغل خلصان',
              icon: Icons.verified,
              color: ItemSection.finished.tint,
              successFeedback: true,
              onTap: () {
                AppStore.instance.moveTo(item, ItemSection.finished);
                AppToast.show('اتنقل إلى شغل خلصان', kind: ToastKind.success);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _checkRow(bool isDark, AppItem item, TweakCheck check) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        check.isDone = !check.isDone;
        item.lastUpdated = DateTime.now();
        AppStore.instance.update(item);
      },
      onLongPress: () {
        _deleteCheck(item, check);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: <Widget>[
            Icon(
              check.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 18,
              color: check.isDone
                  ? ItemSection.finished.color
                  : AppTheme.textTertiary(isDark),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                check.title,
                style: AppTheme.style(
                  isDark: isDark,
                  size: 12,
                  weight: FontWeight.w500,
                  color: check.isDone
                      ? AppTheme.textSecondary(isDark)
                      : AppTheme.textPrimary(isDark),
                  height: 1.4,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                _deleteCheck(item, check);
              },
              child: Padding(
                padding: const EdgeInsets.only(right: 4, left: 4),
                child: Icon(
                  Icons.close,
                  size: 14,
                  color: AppTheme.textTertiary(isDark),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // MARK: - التنبيه

  Widget _reminder(BuildContext context, bool isDark, AppItem item) {
    return GlassCard(
      padding: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(title: 'التنبيه', icon: Icons.notifications_active),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'تنبيه قبل الموعد',
                      style: AppTheme.style(
                        isDark: isDark,
                        size: 12,
                        weight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.notificationsEnabled ? 'مفعّل' : 'مقفول',
                      style: AppTheme.style(
                        isDark: isDark,
                        size: 10,
                        color: AppTheme.textTertiary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: item.notificationsEnabled,
                onChanged: (bool value) {
                  item.notificationsEnabled = value;
                  item.lastUpdated = DateTime.now();
                  AppStore.instance.update(item);
                },
              ),
            ],
          ),
          if (item.notificationsEnabled) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              'وقت التنبيه',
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
                child: DropdownButton<int>(
                  value: ReminderOptions.minutes.contains(item.reminderOffsetMinutes)
                      ? item.reminderOffsetMinutes
                      : 30,
                  isExpanded: true,
                  isDense: true,
                  dropdownColor: isDark ? const Color(0xFF1B1F2A) : Colors.white,
                  style: AppTheme.style(
                    isDark: isDark,
                    size: 12,
                    weight: FontWeight.w700,
                  ),
                  items: <DropdownMenuItem<int>>[
                    for (final int value in ReminderOptions.minutes)
                      DropdownMenuItem<int>(
                        value: value,
                        child: Text(ReminderOptions.label(value)),
                      ),
                  ],
                  onChanged: (int? value) {
                    if (value == null) return;
                    item.reminderOffsetMinutes = value;
                    item.lastUpdated = DateTime.now();
                    AppStore.instance.update(item);
                  },
                ),
              ),
            ),
            if (item.effectiveDate != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                item.reminderTime != null && item.reminderTime!.isAfter(DateTime.now())
                    ? 'التنبيه المستحق ${AppDate.badge(item.reminderTime!)}'
                    : 'وقت التنبيه فات — هيظهر في التنبيهات المستحقة على الرئيسية',
                style: AppTheme.style(
                  isDark: isDark,
                  size: 10,
                  color: AppTheme.textTertiary(isDark),
                  height: 1.4,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  // MARK: - السجل

  Widget _log(BuildContext context, bool isDark, AppItem item) {
    final List<LogEntry> entries = List<LogEntry>.from(item.log);
    entries.sort((LogEntry a, LogEntry b) => b.date.compareTo(a.date));

    return GlassCard(
      padding: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(title: 'سجل الحركة', icon: Icons.history),
          const SizedBox(height: 8),
          for (final LogEntry entry in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.a(0.55),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          entry.text,
                          style: AppTheme.style(
                            isDark: isDark,
                            size: 11,
                            weight: FontWeight.w500,
                            height: 1.4,
                          ),
                        ),
                        Text(
                          AppDate.dateTime(entry.date),
                          style: AppTheme.style(
                            isDark: isDark,
                            size: 9,
                            color: AppTheme.textTertiary(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _footer(bool isDark, AppItem item) {
    return Column(
      children: <Widget>[
        Text(
          'أُضيف: ${AppDate.dateTime(item.createdAt)}',
          style: AppTheme.style(
            isDark: isDark,
            size: 10,
            color: AppTheme.textTertiary(isDark),
          ),
        ),
        Text(
          'آخر تعديل: ${AppDate.dateTime(item.lastUpdated)}',
          style: AppTheme.style(
            isDark: isDark,
            size: 10,
            color: AppTheme.textTertiary(isDark),
          ),
        ),
      ],
    );
  }

  // MARK: - عمليات

  void _addCheck(AppItem item) {
    final String text = _checkController.text.trim();
    if (text.isEmpty) return;
    item.tweakChecks.add(TweakCheck(
      id: 'check-${DateTime.now().microsecondsSinceEpoch}',
      title: text,
      createdAt: DateTime.now(),
    ));
    item.lastUpdated = DateTime.now();
    _checkController.clear();
    AppStore.instance.update(item);
  }

  void _deleteCheck(AppItem item, TweakCheck check) {
    item.tweakChecks.removeWhere((TweakCheck e) => e.id == check.id);
    item.lastUpdated = DateTime.now();
    AppStore.instance.update(item);
  }

  Future<void> _handleMenu(BuildContext context, AppItem item, String value) async {
    if (value == 'delete') {
      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('حذف العنصر؟'),
            content: const Text('سيتم حذف العنصر نهائياً ولا يمكن استرجاعه.'),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(false);
                },
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                },
                child: const Text('حذف', style: TextStyle(color: Color(0xFFEF4444))),
              ),
            ],
          );
        },
      );
      if (confirmed == true) {
        final String id = item.id;
        final String title = item.title;
        Navigator.of(context).pop();
        AppStore.instance.remove(id);
        AppToast.show('اتحذف: $title', kind: ToastKind.success);
      }
      return;
    }

    if (value.startsWith('move:')) {
      final String name = value.substring(5);
      final ItemSection target = enumFromName(
        ItemSection.values,
        name,
        item.section,
      );
      await AppStore.instance.moveTo(item, target);
      AppToast.show('اتنقل إلى ${target.title}', kind: ToastKind.success);
    }
  }
}
