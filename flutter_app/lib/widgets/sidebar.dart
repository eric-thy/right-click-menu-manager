import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import 'motion.dart';

class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.state,
    required this.onSelect,
    this.compact = false,
  });

  final AppState state;
  final ValueChanged<NavSection> onSelect;
  final bool compact;

  static const List<String> _groups = ['概览', '右键位置', '菜单来源', '更多'];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: compact ? 72 : 236,
      decoration: const BoxDecoration(
        color: AppColors.sidebar,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(compact ? 9 : 11, 2, 11, 10),
                children: [
                  for (final group in _groups) ...[
                    if (!compact)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 10, 10, 5),
                        child: Text(
                          group,
                          style: const TextStyle(
                            fontSize: 10,
                            height: 1.2,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.5,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ),
                    for (final spec in sectionSpecs.values
                        .where((spec) => spec.group == group))
                      _NavItem(
                        spec: spec,
                        selected: state.section == spec.section,
                        count: _shouldShowCount(spec.section)
                            ? state.countFor(spec.section)
                            : null,
                        compact: compact,
                        showUpdateDot: spec.section == NavSection.about &&
                            state.availableUpdate != null,
                        onTap: () => onSelect(spec.section),
                      ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(compact ? 9 : 12, 4, 12, 12),
              child: compact
                  ? _permissionDot()
                  : _permissionCard(context),
            ),
          ],
        ),
      ),
    );
  }

  bool _shouldShowCount(NavSection section) {
    return section != NavSection.dashboard &&
        section != NavSection.settings &&
        section != NavSection.about;
  }

  Widget _permissionDot() {
    final elevated = state.elevated;
    return Tooltip(
      message: elevated ? '管理员权限' : '标准权限',
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: elevated ? AppColors.greenSoft : AppColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(
          elevated ? Icons.verified_user_outlined : Icons.shield_outlined,
          size: 16,
          color: elevated ? AppColors.green : AppColors.textTertiary,
        ),
      ),
    );
  }

  Widget _permissionCard(BuildContext context) {
    final elevated = state.elevated;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            elevated ? Icons.verified_user_outlined : Icons.shield_outlined,
            size: 17,
            color: elevated ? AppColors.green : AppColors.textTertiary,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  elevated ? '管理员权限' : '标准权限',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  elevated ? '系统级项目可修改' : '系统项目需提升权限',
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.circle,
            size: 6,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.spec,
    required this.selected,
    required this.count,
    required this.compact,
    required this.showUpdateDot,
    required this.onTap,
  });

  final SectionSpec spec;
  final bool selected;
  final int? count;
  final bool compact;
  final bool showUpdateDot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.text : AppColors.textSecondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 1),
      child: PressableScale(
        pressedScale: 0.97,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(9),
            hoverColor: const Color(0x14000000),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 190),
              curve: Motion.smooth,
              height: compact ? 38 : 35,
              padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 10),
              decoration: BoxDecoration(
                color: selected ? AppColors.sidebarSelected : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                mainAxisAlignment: compact
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        spec.icon,
                        size: 17,
                        color: selected
                            ? AppColors.text
                            : AppColors.textSecondary,
                      ),
                      if (showUpdateDot)
                        Positioned(
                          right: -3,
                          top: -2,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 9),
                    Expanded(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 190),
                        curve: Motion.smooth,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.2,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w500,
                          color: foreground,
                        ),
                        child: Text(
                          spec.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    if (count != null)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 190),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? Colors.white.withValues(alpha: 0.7)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w500,
                            color: selected
                                ? AppColors.textSecondary
                                : AppColors.textTertiary,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
