import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_store.dart';
import '../models/item_enums.dart';
import '../theme/app_theme.dart';
import '../utils/app_date.dart';
import '../widgets/common.dart';
import '../utils/live_activity.dart';
import '../widgets/theme_reveal.dart';
import '../widgets/glass_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final AppStore store = AppStore.instance;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
        children: <Widget>[
          Text(
            'الإعدادات',
            style: AppTheme.style(isDark: isDark, size: 24, weight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          _themeCard(context, isDark, store),
          const SizedBox(height: 14),
          _notificationsCard(context, isDark),
          const SizedBox(height: 14),
          _liveActivityCard(context, isDark),
          const SizedBox(height: 14),
          _defaultOffsetCard(context, isDark, store),
          const SizedBox(height: 14),
          _backupCard(context, isDark, store),
          const SizedBox(height: 14),
          _statsCard(isDark, store),
          const SizedBox(height: 14),
          _aboutCard(isDark, store),
        ],
      ),
    );
  }

  Widget _cardTitle(bool isDark, String title, IconData icon) {
    return SectionHeader(title: title, icon: icon);
  }

  Widget _themeCard(BuildContext context, bool isDark, AppStore store) {
    return GlassCard(
      padding: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle(isDark, 'المظهر', Icons.brightness_auto),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _ThemeChip(
                  label: 'تلقائي',
                  icon: Icons.brightness_auto,
                  selected: store.themeMode.value == ThemeMode.system,
                  onTap: () {
                    store.setThemeMode(ThemeMode.system);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ThemeChip(
                  label: 'فاتح',
                  icon: Icons.wb_sunny,
                  selected: store.themeMode.value == ThemeMode.light,
                  onTap: () {
                    store.setThemeMode(ThemeMode.light);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ThemeChip(
                  label: 'غامق',
                  icon: Icons.nightlight_round,
                  selected: store.themeMode.value == ThemeMode.dark,
                  onTap: () {
                    store.setThemeMode(ThemeMode.dark);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Widget _liveActivityCard(BuildContext context, bool isDark) {
    return GlassCard(
      padding: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle(isDark, 'الجزيرة الديناميكية', Icons.bolt),
          const SizedBox(height: 10),
          Text(
            'الجزيرة بتظهر لما يكون فيه موعد خلال الأسبوع الجاي أو موعد فات وقته. '
            'لو مفيش أي حاجة قريبة مش هتظهر، وده مش عطل. دوس تجربة عشان تتأكد إنها شغالة على جهازك.',
            style: AppTheme.style(
              isDark: isDark,
              size: 11,
              color: AppTheme.textSecondary(isDark),
              height: 1.7,
            ),
          ),
          const SizedBox(height: 12),
          GhostButton(
            label: 'جرّب الجزيرة دلوقتي',
            icon: Icons.play_arrow_rounded,
            onTap: () async {
              final String result = await LiveActivity.test();
              AppToast.show(
                result,
                kind: result.contains('فشلت') || result.contains('مش متسجل')
                    ? ToastKind.warning
                    : ToastKind.success,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _notificationsCard(BuildContext context, bool isDark) {
    return GlassCard(
      padding: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle(isDark, 'التنبيهات', Icons.notifications_active),
          const SizedBox(height: 10),
          Text(
            'النسخة دي بتشتغل في المتصفح، وإشعارات النظام مش متاحة على الويب بشكل موثوق. '
            'بدل منها التطبيق بيعرض تنبيهات داخل التطبيق: أي عنصر فات وقت تنبيهه ولسه مخلصش '
            'بيظهر في شريط "تنبيهات مستحقة" على الرئيسية، وكل العناصر المتأخرة بتتعلم بالأحمر.',
            style: AppTheme.style(
              isDark: isDark,
              size: 11,
              color: AppTheme.textSecondary(isDark),
              height: 1.7,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0x1FF59E0B),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x40F59E0B), width: 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(Icons.info_outline, size: 14, color: Color(0xFFF59E0B)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'نسخة الآيفون الأصلية (Swift) فيها إشعارات حقيقية على الجهاز. '
                    'النسخة دي مخصصة إنك تشوف التصميم وتشتغل عليه من اللابتوب.',
                    style: AppTheme.style(
                      isDark: isDark,
                      size: 10,
                      color: AppTheme.textSecondary(isDark),
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _defaultOffsetCard(BuildContext context, bool isDark, AppStore store) {
    return GlassCard(
      padding: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle(isDark, 'التنبيه الافتراضي', Icons.timer),
          const SizedBox(height: 10),
          Text(
            'الوقت اللي هيستخدمه أي عنصر جديد',
            style: AppTheme.style(
              isDark: isDark,
              size: 11,
              weight: FontWeight.w500,
              color: AppTheme.textSecondary(isDark),
            ),
          ),
          const SizedBox(height: 6),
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
                value: ReminderOptions.minutes.contains(store.defaultReminderOffset)
                    ? store.defaultReminderOffset
                    : 30,
                isExpanded: true,
                isDense: true,
                dropdownColor: isDark ? const Color(0xFF1B1F2A) : Colors.white,
                style: AppTheme.style(isDark: isDark, size: 12, weight: FontWeight.w700),
                items: <DropdownMenuItem<int>>[
                  for (final int value in ReminderOptions.minutes)
                    DropdownMenuItem<int>(
                      value: value,
                      child: Text(ReminderOptions.label(value)),
                    ),
                ],
                onChanged: (int? value) {
                  if (value == null) return;
                  store.setDefaultOffset(value);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _backupCard(BuildContext context, bool isDark, AppStore store) {
    return GlassCard(
      padding: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle(isDark, 'البيانات', Icons.storage),
          const SizedBox(height: 10),
          Text(
            'البيانات محفوظة في المتصفح وبتفضل موجودة بعد إعادة تحميل الصفحة أو قفل الجهاز.',
            style: AppTheme.style(
              isDark: isDark,
              size: 11,
              color: AppTheme.textSecondary(isDark),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'عرض نسخة احتياطية (JSON)',
            icon: Icons.download,
            onTap: () {
              _showBackup(context, isDark, store);
            },
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              _confirmReset(context, store);
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                color: const Color(0x14EF4444),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0x40EF4444), width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(Icons.delete_outline, size: 15, color: Color(0xFFEF4444)),
                  const SizedBox(width: 7),
                  Text(
                    'مسح كل البيانات',
                    style: AppTheme.style(
                      isDark: isDark,
                      size: 12,
                      weight: FontWeight.w700,
                      color: const Color(0xFFEF4444),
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

  Widget _statsCard(bool isDark, AppStore store) {
    return GlassCard(
      padding: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle(isDark, 'إحصائيات', Icons.bar_chart),
          const SizedBox(height: 8),
          for (final ItemSection section in ItemSection.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: <Widget>[
                  Icon(section.icon, size: 13, color: section.color),
                  const SizedBox(width: 8),
                  Text(
                    section.title,
                    style: AppTheme.style(
                      isDark: isDark,
                      size: 12,
                      weight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${store.countIn(section)}',
                    style: AppTheme.style(
                      isDark: isDark,
                      size: 12,
                      weight: FontWeight.w700,
                      color: AppTheme.textSecondary(isDark),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _aboutCard(bool isDark, AppStore store) {
    return GlassCard(
      padding: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle(isDark, 'عن التطبيق', Icons.info_outline),
          const SizedBox(height: 8),
          _aboutRow(isDark, 'الإصدار', '1.0'),
          _aboutRow(isDark, 'التقنيات', 'Flutter · Material 3'),
          _aboutRow(isDark, 'إجمالي العناصر', '${store.items.length}'),
          _aboutRow(isDark, 'الخط', 'Tajawal'),
        ],
      ),
    );
  }

  Widget _aboutRow(bool isDark, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: AppTheme.style(isDark: isDark, size: 12, weight: FontWeight.w500),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTheme.style(
              isDark: isDark,
              size: 12,
              weight: FontWeight.w700,
              color: AppTheme.textSecondary(isDark),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showBackup(BuildContext context, bool isDark, AppStore store) async {
    final String json = store.exportJson();
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('نسخة احتياطية'),
          content: SizedBox(
            width: 360,
            height: 320,
            child: SingleChildScrollView(
              child: SelectableText(
                json,
                style: AppTheme.style(
                  isDark: isDark,
                  size: 10,
                  weight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('إغلاق'),
            ),
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: json));
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
                AppToast.show('تم نسخ النسخة الاحتياطية', kind: ToastKind.success);
              },
              child: const Text('نسخ'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmReset(BuildContext context, AppStore store) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('مسح كل البيانات؟'),
          content: const Text('هيتم حذف كل المواعيد والمهام نهائياً. الخطوة دي مش بترجع.'),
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
              child: const Text('مسح', style: TextStyle(color: Color(0xFFEF4444))),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final List<String> ids = store.items.map((dynamic item) => item.id as String).toList();
      for (final String id in ids) {
        await store.remove(id);
      }
      AppToast.show('تم مسح كل البيانات', kind: ToastKind.warning);
    }
  }
}

/// خيار مظهر واحد، مع نبضة تخرج من نقطة الضغط.
class _ThemeChip extends StatefulWidget {
  const _ThemeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_ThemeChip> createState() => _ThemeChipState();
}

class _ThemeChipState extends State<_ThemeChip> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color foreground =
        widget.selected ? Colors.white : AppTheme.textSecondary(isDark);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (widget.selected) return;
        HapticFeedback.selectionClick();
        _pulse.forward(from: 0);
        final RenderObject? object = context.findRenderObject();
        final Offset origin = object is RenderBox
            ? object.localToGlobal(object.size.center(Offset.zero))
            : Offset.zero;
        ThemeReveal.run(
          context: context,
          globalOrigin: origin,
          apply: widget.onTap,
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: widget.selected
                    ? AppTheme.accent.solid
                    : (isDark ? const Color(0x14FFFFFF) : const Color(0x08000000)),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: widget.selected
                      ? AppTheme.accent.mix(0.3)
                      : AppTheme.cardStroke(isDark),
                  width: 1,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(widget.icon, size: 17, color: foreground),
                  const SizedBox(height: 5),
                  Text(
                    widget.label,
                    style: AppTheme.style(
                      isDark: isDark,
                      size: 10,
                      weight: FontWeight.w700,
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (BuildContext context, Widget? child) {
                    return CustomPaint(
                      painter: _PulsePainter(
                        progress: _pulse.value,
                        color: AppTheme.accent.a(0.55 * (1 - _pulse.value)),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  const _PulsePainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final double radius = size.width * 0.85 * progress;
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = color;
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), radius, paint);
  }

  @override
  bool shouldRepaint(_PulsePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
