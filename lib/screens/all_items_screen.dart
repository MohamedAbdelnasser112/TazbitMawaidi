import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/app_item.dart';
import '../models/item_enums.dart';
import '../theme/app_theme.dart';
import '../widgets/badges.dart';
import '../widgets/common.dart';
import '../widgets/glass_card.dart';
import '../widgets/item_row.dart';
import 'routes.dart';

class AllItemsScreen extends StatefulWidget {
  const AllItemsScreen({super.key, this.active = true});

  /// تصبح true عند فتح التاب، فتبدأ الحركة أول مرة فقط.
  final bool active;

  @override
  State<AllItemsScreen> createState() => _AllItemsScreenState();
}

class _AllItemsScreenState extends State<AllItemsScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  ItemSection? _sectionFilter;
  SortMode _sort = SortMode.newest;

  late final AnimationController _intro;
  bool _played = false;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 760),
    );
    if (widget.active) {
      _played = true;
      _intro.forward();
    }
  }

  @override
  void didUpdateWidget(covariant AllItemsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_played) {
      _played = true;
      _intro.forward(from: 0);
    }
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
        final List<AppItem> visible = _visibleItems(store.items);

        return SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Row(
                  children: <Widget>[
                    Text(
                      'كل العناصر',
                      style: AppTheme.style(
                        isDark: isDark,
                        size: 24,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    PopupMenuButton<SortMode>(
                      icon: const Icon(Icons.sort, size: 20),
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
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppTextField(
                  controller: _searchController,
                  hint: 'ابحث في كل الأقسام',
                  onChanged: (String value) {
                    setState(() {
                      _query = value;
                    });
                  },
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: <Widget>[
                    _chip(
                      label: 'الكل',
                      selected: _sectionFilter == null,
                      color: AppTheme.accent,
                      onTap: () {
                        setState(() {
                          _sectionFilter = null;
                        });
                      },
                    ),
                    for (final ItemSection section in ItemSection.values)
                      _chip(
                        label: section.shortTitle,
                        selected: _sectionFilter == section,
                        color: section.tint,
                        onTap: () {
                          setState(() {
                            _sectionFilter =
                                _sectionFilter == section ? null : section;
                          });
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: <Widget>[
                    Text(
                      '${visible.length} عنصر',
                      style: AppTheme.style(
                        isDark: isDark,
                        size: 11,
                        color: AppTheme.textSecondary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: visible.isEmpty
                    ? SingleChildScrollView(
                        child: EmptyState(
                          icon: Icons.inbox,
                          title: 'مفيش عناصر',
                          message: 'أضف أول ميعاد أو مهمة وهيظهر هنا فوراً.',
                          actionTitle: 'إضافة عنصر',
                          onAction: () {
                            Routes.openEditor(context, section: ItemSection.appointment);
                          },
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 5, right: 2),
                                  child: SectionBadge(section: item.section, compact: true),
                                ),
                                TappableItemRow(
                                  item: item,
                                  heroTag: 'all-${item.id}',
                                  onTap: () {
                                    Routes.openItem(context, item.id,
                                        heroTag: 'all-${item.id}');
                                  },
                                  onLongPressStart: (Offset origin) {
                                    _openQuickActions(context, item, origin);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required Tint color,
    required VoidCallback onTap,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(left: 7),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? color.solid : color.a(isDark ? 0.16 : 0.12),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Center(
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
        ),
      ),
    );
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

  List<AppItem> _visibleItems(List<AppItem> source) {
    List<AppItem> result = List<AppItem>.from(source);

    if (_sectionFilter != null) {
      result = result.where((AppItem item) => item.section == _sectionFilter).toList();
    }

    final String query = _query.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((AppItem item) {
        return item.title.toLowerCase().contains(query) ||
            item.details.toLowerCase().contains(query) ||
            item.notes.toLowerCase().contains(query) ||
            item.reason.toLowerCase().contains(query);
      }).toList();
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
