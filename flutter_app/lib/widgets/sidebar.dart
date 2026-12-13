import 'package:flutter/material.dart' hide Text;

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../translation.dart';
import 'localized_text.dart';
import 'motion.dart';

const _rail = 52.0;
const _wide = 236.0;
const _inset = 6.0;
const _slot = _rail - 2 * _inset;
const _groupHeight = 17.0;

class AppSidebar extends StatelessWidget {
  AppSidebar({
    super.key,
    required this.state,
    required this.onSelect,
    required this.collapsed,
    required this.onToggle,
  });

  final AppState state;
  final ValueChanged<NavSection> onSelect;
  final bool collapsed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final elevated = state.elevated;
    final permission = elevated ? '管理员权限' : '标准权限';
    final progress = collapsed ? 0.0 : 1.0;
    // Keep the counts and nav subtree out of the per-frame animation builder.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: progress, end: progress),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOutCubic,
      child: Expanded(child: _navigation(context)),
      builder: (context, t, navigation) {
        return Container(
          width: _rail + (_wide - _rail) * t,
          color: AppColors.sidebar,
          foregroundDecoration: BoxDecoration(
            border: Border(right: BorderSide(color: AppColors.border)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: _inset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 48,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Tooltip(
                    message: translateForLocale(
                      collapsed ? '展开侧栏' : '收起侧栏',
                      language,
                    ),
                    child: IconButton(
                      onPressed: onToggle,
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        fixedSize: const Size.square(_slot),
                        padding: EdgeInsets.zero,
                        foregroundColor: AppColors.textSecondary,
                      ),
                      icon: CustomPaint(
                        key: const ValueKey('sidebar-toggle'),
                        size: const Size.square(24),
                        painter: _PanelPainter(t, AppColors.textSecondary),
                      ),
                    ),
                  ),
                ),
              ),
              navigation!,
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 6),
                child: Tooltip(
                  message: collapsed
                      ? translateForLocale(permission, language)
                      : '',
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.card.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: SizedBox(
                      height: 42,
                      child: _RailRow(
                        icon: Icon(
                          elevated
                              ? Icons.verified_user_outlined
                              : Icons.shield_outlined,
                          size: 19,
                          color: elevated
                              ? AppColors.green
                              : AppColors.textSecondary,
                        ),
                        label: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              permission,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 11.5,
                                height: 1.2,
                                fontWeight: FontWeight.w600,
                                color: AppColors.text,
                              ),
                            ),
                            Text(
                              elevated ? '系统级项目可修改' : '系统项目需提升权限',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                height: 1.25,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _navigation(BuildContext context) {
    final specs = sectionSpecs.values;
    final language = Localizations.localeOf(context).languageCode;
    final groups = specs.map((spec) => spec.group).toSet();
    final counts = {
      for (final spec in specs)
        if (spec.isEntryPage) spec.section: state.countFor(spec.section),
    };
    return LayoutBuilder(
      builder: (context, bounds) {
        final step =
            ((bounds.maxHeight - _groupHeight * groups.length) / specs.length)
                .clamp(34.0, 44.0);
        final rows = <Widget>[];
        double y = 0;
        double indicator = 0;
        for (final group in groups) {
          rows.add(
            SizedBox(
              height: _groupHeight,
              child: _Reveal(
                child: Padding(
                  padding: const EdgeInsets.only(left: 11),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      group,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.1,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          y += _groupHeight;
          for (final spec in specs.where((s) => s.group == group)) {
            final selected = state.section == spec.section;
            if (selected) indicator = y + step / 2 - 8;
            final count = counts[spec.section];
            final color = selected ? AppColors.text : AppColors.textSecondary;
            final title = translateForLocale(spec.label, language);
            rows.add(
              SizedBox(
                height: step,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 1),
                  child: Semantics(
                    selected: selected,
                    label: collapsed ? title : null,
                    child: Tooltip(
                      message: collapsed ? title : '',
                      excludeFromSemantics: true,
                      child: Material(
                        animationDuration: Motion.normal,
                        color: selected
                            ? AppColors.sidebarSelected
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(11),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(11),
                          onTap: () => onSelect(spec.section),
                          child: _RailRow(
                            icon: Badge(
                              isLabelVisible:
                                  spec.section == NavSection.about &&
                                  state.availableUpdate != null,
                              backgroundColor: AppColors.accent,
                              child: Icon(spec.icon, color: color, size: 20),
                            ),
                            label: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    spec.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: color,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ),
                                if (count != null)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 5,
                                      right: 12,
                                    ),
                                    child: Text(
                                      '$count',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            y += step;
          }
        }
        return SingleChildScrollView(
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              ),
              AnimatedPositioned(
                duration: Motion.normal,
                curve: Motion.smooth,
                top: indicator,
                left: 0,
                width: 3,
                height: 16,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// The icon always occupies exactly the same slot, including mid-transition.
class _RailRow extends StatelessWidget {
  const _RailRow({required this.icon, required this.label});
  final Widget icon;
  final Widget label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: _slot,
        child: Center(child: icon),
      ),
      Expanded(
        child: _Reveal(leading: _slot, child: label),
      ),
    ],
  );
}

class _Reveal extends StatelessWidget {
  const _Reveal({this.leading = 0, required this.child});
  final double leading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Lay out labels at their final width so counts and long translations
    // never wrap or reflow as the rail narrows.
    final full = _wide - 2 * _inset - leading;
    return LayoutBuilder(
      builder: (_, constraints) {
        final t = 1 - (full - constraints.maxWidth) / (_wide - _rail);
        if (t <= 0.4) return const SizedBox.shrink();
        return ClipRect(
          child: OverflowBox(
            alignment: Alignment.centerLeft,
            minWidth: full,
            maxWidth: full,
            child: Opacity(
              opacity: ((t - 0.4) / 0.6).clamp(0.0, 1.0),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class _PanelPainter extends CustomPainter {
  const _PanelPainter(this.progress, this.color);
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(3, 4.5, 21, 19.5),
        const Radius.circular(3.4),
      ),
      stroke,
    );
    final divider = 8.4 + 3.4 * progress;
    canvas.drawLine(Offset(divider, 5), Offset(divider, 19), stroke);
    stroke.style = PaintingStyle.fill;
    for (final y in [8.8, 11.5, 14.2]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(4.8, y - .9, 1.8 + 3.4 * progress, 1.8),
          const Radius.circular(.9),
        ),
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_PanelPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
