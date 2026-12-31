import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/app_item.dart';
import '../models/item_enums.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/glass_card.dart';
import '../widgets/item_row.dart';
import 'routes.dart';

class SectionListScreen extends StatefulWidget {
  const SectionListScreen({super.key, required this.section});

  final ItemSection section;

  @override
  State<SectionListScreen> createState() => _SectionListScreenState();
}

class _SectionListScreenState extends State<SectionListScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  ItemStatus? _statusFilter;
  ItemPriority? _priorityFilter;
  SortMode _sort = SortMode.newest;

  late final AnimationController _intro;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 760),
    );
    _intro.forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (BuildContext context, Widget? child) {
        final AppStore store = AppStore.instance;
        final List<AppItem> all = store.itemsIn(widget.section);
        final List<AppItem> visible = _visibleItems(all);

        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(widget.section.title),
            actions: <Widget>[
              PopupMenuButton<SortMode>(
                icon: const Icon(Icons.sort),
                tooltip: 'ترتيب',
                onSelected: (SortMode mode) {
                  setState(() {
                    _sort = mode;
                  });
                },
                itemBuilder: (BuildContext menuContext) {
                  return <PopupMenuEntry<SortMode>>[
                    for (final SortMode mode in SortMode.values)
                      PopupMenuItem<SortMode>(
                        value: mode,
                        child: Row(
                          children: <Widget>[
                            Icon(
                              mode.icon,
                              size: 15,
                              color: mode == _sort
                                  ? AppTheme.accent.solid
                                  : AppTheme.textSecondary(isDark),
                            ),
                            const SizedBox(width: 9),
                            Text(
                              mode.title,
                              style: AppTheme.style(
                                isDark: isDark,
                                size: 12,
                                weight: mode == _sort
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ];
                },
              ),
              IconButton(
                icon: Badge(
                  isLabelVisible: _statusFilter != null || _priorityFilter != null,
                  backgroundColor: AppTheme.accent.solid,
                  child: const Icon(Icons.filter_list),
                ),
                tooltip: 'فلترة',
                onPressed: _openFilters,
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: AppTextField(
                  controller: _searchController,
                  hint: 'ابحث بالاسم أو الوصف',
                  onChanged: (String value) {
                    setState(() {
                      _query = value;
                    });
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: <Widget>[
                    Text(
                      '${visible.length} من ${all.length}',
                      style: AppTheme.style(
                        isDark: isDark,
                        size: 11,
                        color: AppTheme.textSecondary(isDark),
                      ),
                    ),
                    const Spacer(),
                    if (_statusFilter != null || _priorityFilter != null)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _statusFilter = null;
                            _priorityFilter = null;
                          });
                        },
                        child: Text(
                          'مسح الفلاتر',
                          style: AppTheme.style(
                            isDark: isDark,
                            size: 11,
                            weight: FontWeight.w700,
                            color: AppTheme.accent.solid,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? SingleChildScrollView(
                        child: EmptyState(
                          icon: widget.section.icon,
                          title: all.isEmpty ? 'القسم فاضي' : 'مفيش نتايج',
                          message: all.isEmpty
                              ? 'ابدأ بإضافة أول عنصر في ${widget.section.title}.'
                              : 'جرّب كلمة بحث تانية أو امسح الفلاتر.',
                          actionTitle: all.isEmpty ? 'إضافة عنصر' : null,
                          onAction: all.isEmpty
                              ? () {
                                  Routes.openEditor(context, section: widget.section);
                                }
                              : null,
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        itemCount: visible.length,
                        separatorBuilder: (BuildContext context, int index) {
                          return const SizedBox(height: 9);
                        },
                        itemBuilder: (BuildContext context, int index) {
                          final AppItem item = visible[index];
                          return Stagger(
                            controller: _intro,
                            index: index,
                            step: 0.05,
                            child: _row(context, isDark, item),
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: GlassQuickAdd(
            actions: <GlassQuickAction>[
              GlassQuickAction(
                label: 'إضافة',
                icon: Icons.add,
                color: widget.section.color,
                onTap: () {
                  Routes.openEditor(context, section: widget.section);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(BuildContext context, bool isDark, AppItem item) {
    return Dismissible(
      key: ValueKey<String>(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (DismissDirection direction) {
        return _confirmDelete(context);
      },
      onDismissed: (DismissDirection direction) {
        AppStore.instance.remove(item.id);
      },
      child: TappableItemRow(
        item: item,
        heroTag: 'section-${item.id}',
        onTap: () {
          Routes.openItem(context, item.id, heroTag: 'section-${item.id}');
        },
        onLongPressStart: (Offset origin) {
          _openQuickActions(context, item, origin);
        },
      ),
    );
  }


  // MARK: - إجراءات الضغط المطوّل

  void _openQuickActions(BuildContext context, AppItem item, Offset origin) {
    final List<QuickAction> actions = <QuickAction>[
      QuickAction(
        label: 'تعديل',
        icon: Icons.edit_outlined,
        tint: AppTheme.accent,
        onSelected: () {
          Routes.openEditor(context, itemId: item.id, section: item.section);
        },
      ),
      QuickAction(
        label: item.notificationsEnabled ? 'إسكات' : 'تنبيه',
        icon: item.notificationsEnabled ? Icons.notifications_off : Icons.notifications_active,
        tint: const Tint(245, 158, 51),
        onSelected: () {
          item.notificationsEnabled = !item.notificationsEnabled;
          item.lastUpdated = DateTime.now();
          AppStore.instance.update(item);
          AppToast.show(
            item.notificationsEnabled ? 'التنبيه اتفعّل' : 'التنبيه اتقفل',
            kind: ToastKind.info,
          );
        },
      ),
      QuickAction(
        label: 'نقل',
        icon: Icons.swap_horiz,
        tint: const Tint(115, 92, 240),
        onSelected: () {
          _showMoveSheet(context, item);
        },
      ),
      QuickAction(
        label: 'حذف',
        icon: Icons.delete_outline,
        tint: const Tint(239, 68, 68),
        onSelected: () {
          _deleteWithConfirm(context, item);
        },
      ),
    ];
    showQuickActions(context, origin: origin, actions: actions);
  }

  Future<void> _showMoveSheet(BuildContext context, AppItem item) async {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final ItemSection? target = await showModalBottomSheet<ItemSection>(
      context: context,
      backgroundColor: isDark ? const Color(0xFF171B26) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.cardStroke(isDark),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'نقل إلى قسم',
                  style: AppTheme.style(isDark: isDark, size: 15, weight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                for (final ItemSection section in ItemSection.values)
                  if (section != item.section)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(section.icon, color: section.color, size: 20),
                      title: Text(
                        section.title,
                        style: AppTheme.style(
                          isDark: isDark,
                          size: 13,
                          weight: FontWeight.w500,
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_left,
                        size: 16,
                        color: AppTheme.textTertiary(isDark),
                      ),
                      onTap: () {
                        Navigator.of(sheetContext).pop(section);
                      },
                    ),
              ],
            ),
          ),
        );
      },
    );

    if (target != null) {
      await AppStore.instance.moveTo(item, target);
      AppToast.show('اتنقل إلى ${target.title}', kind: ToastKind.success);
    }
  }

  Future<void> _deleteWithConfirm(BuildContext context, AppItem item) async {
    final bool? confirmed = await _confirmDelete(context);
    if (confirmed == true) {
      final String title = item.title;
      await AppStore.instance.remove(item.id);
      AppToast.show('اتحذف: $title', kind: ToastKind.success);
    }
  }

  Future<bool?> _confirmDelete(BuildContext context) async {
    final bool? result = await showDialog<bool>(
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
    return result;
  }

  Future<void> _openFilters() async {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? const Color(0xFF171B26) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            void apply(VoidCallback change) {
              change();
              setSheetState(() {});
              setState(() {});
            }

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppTheme.cardStroke(isDark),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'فلترة النتائج',
                      style: AppTheme.style(
                        isDark: isDark,
                        size: 15,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'الحالة',
                      style: AppTheme.style(
                        isDark: isDark,
                        size: 11,
                        weight: FontWeight.w700,
                        color: AppTheme.textSecondary(isDark),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: <Widget>[
                        _filterChip(
                          label: 'الكل',
                          selected: _statusFilter == null,
                          color: AppTheme.accent,
                          onTap: () {
                            apply(() {
                              _statusFilter = null;
                            });
                          },
                        ),
                        for (final ItemStatus status in ItemStatus.values)
                          _filterChip(
                            label: status.title,
                            selected: _statusFilter == status,
                            color: status.tint,
                            onTap: () {
                              apply(() {
                                _statusFilter =
                                    _statusFilter == status ? null : status;
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'الأولوية',
                      style: AppTheme.style(
                        isDark: isDark,
                        size: 11,
                        weight: FontWeight.w700,
                        color: AppTheme.textSecondary(isDark),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: <Widget>[
                        _filterChip(
                          label: 'الكل',
                          selected: _priorityFilter == null,
                          color: AppTheme.accent,
                          onTap: () {
                            apply(() {
                              _priorityFilter = null;
                            });
                          },
                        ),
                        for (final ItemPriority priority in ItemPriority.values)
                          _filterChip(
                            label: priority.title,
                            selected: _priorityFilter == priority,
                            color: priority.tint,
                            onTap: () {
                              apply(() {
                                _priorityFilter =
                                    _priorityFilter == priority ? null : priority;
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    PrimaryButton(
                      label: 'تم',
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required Tint color,
    required VoidCallback onTap,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.solid : color.a(isDark ? 0.16 : 0.12),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: AppTheme.style(
            isDark: isDark,
            size: 11,
            weight: FontWeight.w700,
            color: selected ? Colors.white : color.solid,
          ),
        ),
      ),
    );
  }

  List<AppItem> _visibleItems(List<AppItem> source) {
    List<AppItem> result = List<AppItem>.from(source);

    final String query = _query.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((AppItem item) {
        return item.title.toLowerCase().contains(query) ||
            item.details.toLowerCase().contains(query) ||
            item.notes.toLowerCase().contains(query) ||
            item.reason.toLowerCase().contains(query) ||
            item.requiredChanges.toLowerCase().contains(query);
      }).toList();
    }

    if (_statusFilter != null) {
      result = result.where((AppItem item) => item.status == _statusFilter).toList();
    }
    if (_priorityFilter != null) {
      result =
          result.where((AppItem item) => item.priority == _priorityFilter).toList();
    }

    switch (_sort) {
      case SortMode.newest:
        result.sort((AppItem a, AppItem b) => b.createdAt.compareTo(a.createdAt));
        break;
      case SortMode.oldest:
        result.sort((AppItem a, AppItem b) => a.createdAt.compareTo(b.createdAt));
        break;
      case SortMode.dateSoon:
        result.sort((AppItem a, AppItem b) {
          final DateTime da = a.effectiveDate ?? DateTime(2100);
          final DateTime db = b.effectiveDate ?? DateTime(2100);
          return da.compareTo(db);
        });
        break;
      case SortMode.dateLate:
        result.sort((AppItem a, AppItem b) {
          final DateTime da = a.effectiveDate ?? DateTime(1900);
          final DateTime db = b.effectiveDate ?? DateTime(1900);
          return db.compareTo(da);
        });
        break;
      case SortMode.priority:
        result.sort((AppItem a, AppItem b) {
          final int byRank = a.priority.rank.compareTo(b.priority.rank);
          if (byRank != 0) return byRank;
          final DateTime da = a.effectiveDate ?? DateTime(2100);
          final DateTime db = b.effectiveDate ?? DateTime(2100);
          return da.compareTo(db);
        });
        break;
      case SortMode.title:
        result.sort((AppItem a, AppItem b) => a.title.compareTo(b.title));
        break;
    }

    return result;
  }
}
