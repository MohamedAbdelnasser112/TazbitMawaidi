import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/app_item.dart';
import '../models/item_enums.dart';
import '../theme/app_theme.dart';
import '../utils/app_date.dart';
import '../widgets/badges.dart';
import '../widgets/common.dart';
import '../widgets/glass_card.dart';
import '../widgets/item_row.dart';
import '../widgets/stat_card.dart';
import 'routes.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 880),
    );
    _intro.forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final AppStore store = AppStore.instance;

    final List<AppItem> todayItems = _todayItems(store);
    final List<AppItem> upcomingItems = _upcomingItems(store);
    final List<AppItem> allOverdue = store.overdueItems;
    final List<AppItem> overdue = allOverdue.take(4).toList();
    final List<AppItem> reminders = store.dueReminders.take(3).toList();

    return SafeArea(
      bottom: false,
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 120),
            children: <Widget>[
              Stagger(
                controller: _intro,
                index: 0,
                child: _header(context, isDark, store),
              ),
              const SizedBox(height: 16),
              if (reminders.isNotEmpty) ...<Widget>[
                Stagger(
                  controller: _intro,
                  index: 1,
                  child: _reminderBanner(context, isDark, reminders),
                ),
                const SizedBox(height: 12),
              ],
              Stagger(
                controller: _intro,
                index: 2,
                child: _focusCard(context, isDark, store, todayItems, allOverdue.length),
              ),
              const SizedBox(height: 18),
              Stagger(
                controller: _intro,
                index: 3,
                child: SectionHeader(title: 'الأقسام', icon: Icons.grid_view),
              ),
              const SizedBox(height: 10),
              _sectionsGrid(context, store),
              const SizedBox(height: 20),
              _itemBlock(
                context,
                isDark,
                title: 'مواعيد النهارده',
                icon: Icons.wb_sunny,
                items: todayItems,
                startIndex: 10,
                heroScope: 'today',
                emptyTitle: 'مفيش مواعيد النهارده',
                emptyMessage: 'يومك فاضي. اضغط + لإضافة ميعاد جديد.',
                emptyIcon: Icons.wb_sunny,
              ),
              const SizedBox(height: 20),
              _itemBlock(
                context,
                isDark,
                title: 'الأقرب',
                icon: Icons.schedule,
                items: upcomingItems,
                startIndex: 11,
                heroScope: 'upcoming',
                emptyTitle: 'مفيش حاجة قادمة',
                emptyMessage: 'أي ميعاد أو مهمة بموعد قادم هيظهر هنا.',
                emptyIcon: Icons.inbox,
              ),
              if (overdue.isNotEmpty) ...<Widget>[
                const SizedBox(height: 20),
                _itemBlock(
                  context,
                  isDark,
                  title: 'متأخر',
                  icon: Icons.warning_amber,
                  items: overdue,
                  startIndex: 12,
                  heroScope: 'overdue',
                  emptyTitle: '',
                  emptyMessage: '',
                  emptyIcon: Icons.warning_amber,
                ),
              ],
            ],
          ),
          Positioned(
            left: 18,
            bottom: 18,
            child: GlassQuickAdd(
              actions: <GlassQuickAction>[
                GlassQuickAction(
                  label: 'موعد',
                  icon: Icons.event_available,
                  color: ItemSection.appointment.color,
                  onTap: () {
                    Routes.openEditor(context, section: ItemSection.appointment);
                  },
                ),
                GlassQuickAction(
                  label: 'مهمة',
                  icon: Icons.checklist_rtl,
                  color: ItemSection.toFinish.color,
                  onTap: () {
                    Routes.openEditor(context, section: ItemSection.toFinish);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // MARK: - الرأس

  Widget _header(BuildContext context, bool isDark, AppStore store) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                _greeting(),
                style: AppTheme.style(
                  isDark: isDark,
                  size: 12,
                  color: AppTheme.textSecondary(isDark),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'تظبيط مواعيدي',
                style: AppTheme.style(isDark: isDark, size: 25, weight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(
                AppDate.full(DateTime.now()),
                style: AppTheme.style(
                  isDark: isDark,
                  size: 11,
                  color: AppTheme.textTertiary(isDark),
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: <Color>[AppTheme.accent.solid, AppTheme.accent.mix(0.30)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppTheme.accent.a(0.40),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(Icons.event_note, color: Colors.white, size: 21),
        ),
      ],
    );
  }

  String _greeting() {
    final int hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير';
    if (hour < 17) return 'نهارك سعيد';
    return 'مساء الخير';
  }

  // MARK: - تنبيهات داخلية

  Widget _reminderBanner(BuildContext context, bool isDark, List<AppItem> reminders) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[const Color(0x33F59E0B), const Color(0x14F59E0B)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x4DF59E0B), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.notifications_active, size: 15, color: Color(0xFFF59E0B)),
              const SizedBox(width: 7),
              Text(
                'تنبيهات مستحقة',
                style: AppTheme.style(
                  isDark: isDark,
                  size: 12,
                  weight: FontWeight.w700,
                  color: const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final AppItem item in reminders)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: GestureDetector(
                onTap: () {
                  Routes.openItem(context, item.id, heroTag: 'reminder-${item.id}');
                },
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: item.section.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        item.title.isEmpty ? 'بدون اسم' : item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.style(
                          isDark: isDark,
                          size: 12,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      AppDate.badge(item.effectiveDate ?? DateTime.now()),
                      style: AppTheme.style(
                        isDark: isDark,
                        size: 10,
                        color: AppTheme.textSecondary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // MARK: - بطاقة التركيز

  Widget _focusCard(
    BuildContext context,
    bool isDark,
    AppStore store,
    List<AppItem> todayItems,
    int overdueCount,
  ) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'ملخص اليوم',
                style: AppTheme.style(isDark: isDark, size: 14, weight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '${store.items.length} عنصر إجمالي',
                style: AppTheme.style(
                  isDark: isDark,
                  size: 10,
                  color: AppTheme.textTertiary(isDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              MiniStat(
                title: 'مواعيد النهارده',
                value: '${todayItems.length}',
                icon: Icons.wb_sunny,
                color: ItemSection.appointment.color,
              ),
              const SizedBox(width: 9),
              MiniStat(
                title: 'متأخر',
                value: '$overdueCount',
                icon: Icons.warning_amber,
                color: overdueCount == 0 ? ItemSection.finished.color : const Color(0xFFEF4444),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: <Widget>[
              MiniStat(
                title: 'محتاج يخلص',
                value: '${store.countIn(ItemSection.toFinish)}',
                icon: Icons.checklist,
                color: ItemSection.toFinish.color,
              ),
              const SizedBox(width: 9),
              MiniStat(
                title: 'خلصان',
                value: '${store.countIn(ItemSection.finished)}',
                icon: Icons.verified,
                color: ItemSection.finished.color,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // MARK: - شبكة الأقسام

  Widget _sectionsGrid(BuildContext context, AppStore store) {
    final List<Widget> cards = <Widget>[];
    for (final ItemSection section in ItemSection.values) {
      final int position = cards.length;
      cards.add(
        Stagger(
          controller: _intro,
          index: 4 + position,
          step: 0.05,
          child: Pressable(
            onTap: () {
              Routes.openSection(context, section);
            },
            child: StatCard(section: section, count: store.countIn(section)),
          ),
        ),
      );
    }
    return _grid(cards);
  }

  Widget _grid(List<Widget> cards) {
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < cards.length; i += 2) {
      final Widget left = cards[i];
      final Widget right = (i + 1 < cards.length) ? cards[i + 1] : const SizedBox();
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 10));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: left),
            const SizedBox(width: 10),
            Expanded(child: right),
          ],
        ),
      );
    }
    return Column(children: rows);
  }

  // MARK: - كتلة عناصر

  Widget _itemBlock(
    BuildContext context,
    bool isDark, {
    required String title,
    required IconData icon,
    required List<AppItem> items,
    required int startIndex,
    required String heroScope,
    required String emptyTitle,
    required String emptyMessage,
    required IconData emptyIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Stagger(
          controller: _intro,
          index: startIndex,
          child: SectionHeader(title: title, icon: icon, count: items.length),
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Stagger(
            controller: _intro,
            index: startIndex + 1,
            child: GlassCard(
              padding: 4,
              child: EmptyState(icon: emptyIcon, title: emptyTitle, message: emptyMessage),
            ),
          )
        else
          Column(
            children: <Widget>[
              for (int i = 0; i < items.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: 9),
                Stagger(
                  controller: _intro,
                  index: startIndex + 1 + i,
                  step: 0.05,
                  child: TappableItemRow(
                    item: items[i],
                    heroTag: '$heroScope-${items[i].id}',
                    onTap: () {
                      Routes.openItem(context, items[i].id,
                          heroTag: '$heroScope-${items[i].id}');
                    },
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }

  // MARK: - الحسابات

  List<AppItem> _todayItems(AppStore store) {
    final List<AppItem> result = store.items.where((AppItem item) {
      if (item.section != ItemSection.appointment &&
          item.section != ItemSection.toFinish) {
        return false;
      }
      if (item.isOverdue) return false;
      return item.isDueToday;
    }).toList();
    result.sort((AppItem a, AppItem b) {
      final DateTime da = a.date ?? DateTime(1900);
      final DateTime db = b.date ?? DateTime(1900);
      return da.compareTo(db);
    });
    return result;
  }

  List<AppItem> _upcomingItems(AppStore store) {
    final List<AppItem> result = store.items.where((AppItem item) {
      if (item.section == ItemSection.finished) return false;
      if (item.status == ItemStatus.done || item.status == ItemStatus.canceled) {
        return false;
      }
      if (item.isDueToday) return false;
      return item.isUpcoming;
    }).toList();
    result.sort((AppItem a, AppItem b) {
      final DateTime da = a.effectiveDate ?? DateTime(2100);
      final DateTime db = b.effectiveDate ?? DateTime(2100);
      return da.compareTo(db);
    });
    return result.take(5).toList();
  }
}
