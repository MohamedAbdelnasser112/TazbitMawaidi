import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/app_item.dart';
import '../models/item_enums.dart';
import '../theme/app_theme.dart';
import '../utils/app_date.dart';
import 'badges.dart';
import 'glass_card.dart';

/// صف عنصر داخل القوائم.
class ItemRow extends StatelessWidget {
  const ItemRow({super.key, required this.item, this.heroTag});

  final AppItem item;

  /// وسم مشترك مع صفحة التفاصيل لتنفيذ انتقال الكارت إلى الصفحة.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final String subtitle = _subtitle();
    final DateTime? target = item.effectiveDate;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppTheme.cardFill(isDark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: item.isOverdue
              ? const Color(0x59EF4444)
              : AppTheme.cardStroke(isDark),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _iconBubble(),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        item.title.isEmpty ? 'بدون اسم' : item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.style(
                          isDark: isDark,
                          size: 14,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (item.priority == ItemPriority.high ||
                        item.priority == ItemPriority.urgent) ...<Widget>[
                      const SizedBox(width: 6),
                      Icon(Icons.flag, size: 11, color: item.priority.color),
                    ],
                  ],
                ),
                if (target != null) ...<Widget>[
                  const SizedBox(height: 5),
                  _dateLine(isDark, target),
                ],
                if (subtitle.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.style(
                      isDark: isDark,
                      size: 11,
                      color: AppTheme.textTertiary(isDark),
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 7),
                Row(
                  children: <Widget>[
                    StatusPill(status: item.status),
                    if (item.section == ItemSection.needsTweaks &&
                        item.tweakChecks.isNotEmpty) ...<Widget>[
                      const SizedBox(width: 6),
                      _tweakPill(isDark),
                    ],
                    const Spacer(),
                    if (!item.notificationsEnabled)
                      Icon(
                        Icons.notifications_off,
                        size: 11,
                        color: AppTheme.textTertiary(isDark),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBubble() {
    final Widget bubble = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[item.section.color, item.section.tint.mix(0.30)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(item.section.icon, size: 15, color: Colors.white),
    );
    if (heroTag == null) return bubble;
    return Hero(tag: heroTag!, child: bubble);
  }

  Widget _dateLine(bool isDark, DateTime target) {
    final bool overdue = item.isOverdue;
    return Row(
      children: <Widget>[
        Icon(
          Icons.schedule,
          size: 11,
          color: overdue ? const Color(0xFFEF4444) : AppTheme.textSecondary(isDark),
        ),
        const SizedBox(width: 5),
        Text(
          AppDate.badge(target),
          style: AppTheme.style(
            isDark: isDark,
            size: 11,
            weight: FontWeight.w500,
            color: overdue ? const Color(0xFFEF4444) : AppTheme.textSecondary(isDark),
          ),
        ),
        if (overdue) ...<Widget>[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xD9EF4444),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'متأخر',
              style: AppTheme.style(
                isDark: isDark,
                size: 8,
                weight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _tweakPill(bool isDark) {
    final Tint tint = ItemSection.needsTweaks.tint;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: tint.a(isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.checklist, size: 9, color: tint.solid),
          const SizedBox(width: 4),
          Text(
            '${item.completedTweakCount}/${item.tweakChecks.length}',
            style: AppTheme.style(
              isDark: isDark,
              size: 9,
              weight: FontWeight.w700,
              color: tint.solid,
            ),
          ),
        ],
      ),
    );
  }

  String _subtitle() {
    switch (item.section) {
      case ItemSection.appointment:
        return _firstNonEmpty(<String>[item.details, item.notes]);
      case ItemSection.edit:
        final List<String> parts = <String>[];
        if (item.date != null) parts.add('من ${AppDate.dateTime(item.date!)}');
        if (item.proposedDate != null) {
          parts.add('إلى ${AppDate.dateTime(item.proposedDate!)}');
        }
        if (item.reason.isNotEmpty) parts.add(item.reason);
        return parts.join(' · ');
      case ItemSection.toFinish:
        return _firstNonEmpty(<String>[item.details, item.notes]);
      case ItemSection.finished:
        return _firstNonEmpty(<String>[item.workDone, item.details, item.notes]);
      case ItemSection.needsTweaks:
        return _firstNonEmpty(<String>[item.requiredChanges, item.workDone, item.details]);
      case ItemSection.related:
        return _firstNonEmpty(<String>[item.reason, item.notes]);
    }
  }

  String _firstNonEmpty(List<String> values) {
    for (final String value in values) {
      if (value.trim().isNotEmpty) return value.trim();
    }
    return '';
  }
}

/// صف قابل للضغط.
class TappableItemRow extends StatelessWidget {
  const TappableItemRow({
    super.key,
    required this.item,
    required this.onTap,
    this.heroTag,
    this.onLongPressStart,
  });

  final AppItem item;
  final VoidCallback onTap;
  final String? heroTag;
  final void Function(Offset globalPosition)? onLongPressStart;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      onLongPressStart: onLongPressStart,
      child: ItemRow(item: item, heroTag: heroTag),
    );
  }
}

/// إجراء واحد داخل قائمة الضغط المطوّل.
class QuickAction {
  const QuickAction({
    required this.label,
    required this.icon,
    required this.tint,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final Tint tint;
  final VoidCallback onSelected;
}

/// يعرض إجراءات العنصر على قوس حول موضع الإصبع.
Future<void> showQuickActions(
  BuildContext context, {
  required Offset origin,
  required List<QuickAction> actions,
}) async {
  if (actions.isEmpty) return;
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'إغلاق',
    barrierColor: const Color(0x59000000),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (BuildContext dialogContext, Animation<double> animation,
        Animation<double> secondaryAnimation) {
      return _QuickActionLayer(origin: origin, actions: actions);
    },
    transitionBuilder: (BuildContext dialogContext, Animation<double> animation,
        Animation<double> secondaryAnimation, Widget child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

class _QuickActionLayer extends StatefulWidget {
  const _QuickActionLayer({required this.origin, required this.actions});

  final Offset origin;
  final List<QuickAction> actions;

  @override
  State<_QuickActionLayer> createState() => _QuickActionLayerState();
}

class _QuickActionLayerState extends State<_QuickActionLayer>
    with SingleTickerProviderStateMixin {
  final GlobalKey _rootKey = GlobalKey();
  late final AnimationController _controller;
  Offset? _local;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _controller.forward();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      final BuildContext? rootContext = _rootKey.currentContext;
      if (!mounted || rootContext == null) return;
      final RenderObject? box = rootContext.findRenderObject();
      if (box is RenderBox) {
        setState(() {
          _local = box.globalToLocal(widget.origin);
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(QuickAction action) {
    Navigator.of(context).pop();
    action.onSelected();
  }

  @override
  Widget build(BuildContext context) {
    final Offset? local = _local;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.of(context).pop();
      },
      child: SizedBox.expand(
        key: _rootKey,
        child: local == null ? const SizedBox.shrink() : _cluster(context, local),
      ),
    );
  }

  Widget _cluster(BuildContext context, Offset local) {
    final Size size = MediaQuery.of(context).size;
    final int count = widget.actions.length;
    const double ring = 76;
    const double diameter = 52;

    final bool below = local.dy < 210;
    double cx = local.dx;
    double cy = local.dy;
    if (below) {
      if (cy < 110) cy = 110;
    } else {
      if (cy > size.height - 130) cy = size.height - 130;
    }
    if (cx < 74) cx = 74;
    if (cx > size.width - 74) cx = size.width - 74;

    final double spread = math.pi * 0.62;
    final List<Widget> children = <Widget>[];

    children.add(
      Positioned(
        left: local.dx - 9,
        top: local.dy - 9,
        child: IgnorePointer(
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x66FFFFFF), width: 1.5),
            ),
          ),
        ),
      ),
    );

    for (int i = 0; i < count; i++) {
      final double t = count == 1 ? 0.5 : i / (count - 1);
      final double angle = below
          ? (math.pi * 0.19) + t * spread
          : (-math.pi * 0.81) + t * spread;
      final double bx = cx + ring * math.cos(angle);
      final double by = cy + ring * math.sin(angle);
      children.add(
        Positioned(
          left: bx - 45,
          top: by - diameter / 2,
          width: 90,
          child: _animated(
            i,
            Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                GestureDetector(
                  onTap: () {
                    _select(widget.actions[i]);
                  },
                  child: Container(
                    width: diameter,
                    height: diameter,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: <Color>[
                          widget.actions[i].tint.solid,
                          widget.actions[i].tint.mix(0.25),
                        ],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: widget.actions[i].tint.a(0.45),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                      border: Border.all(color: const Color(0x40FFFFFF), width: 1),
                    ),
                    child: Icon(widget.actions[i].icon, size: 21, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xD90B0E16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0x33FFFFFF), width: 1),
                  ),
                  child: Text(
                    widget.actions[i].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Stack(children: children);
  }

  Widget _animated(int index, Widget child) {
    final double start = index * 0.07;
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? built) {
        double value = (_controller.value - start) / 0.45;
        if (value < 0) value = 0;
        if (value > 1) value = 1;
        final double eased = Curves.easeOutBack.transform(value);
        return Opacity(
          opacity: value,
          child: Transform.scale(scale: 0.6 + 0.4 * eased, child: built),
        );
      },
      child: child,
    );
  }
}
