import 'package:flutter/material.dart';

import '../app_state.dart';
import '../constants.dart';
import '../models.dart';
import '../theme.dart';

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
      width: compact ? 76 : 252,
      decoration: const BoxDecoration(
        color: AppColors.sidebar,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(compact ? 14 : 18, 20, 12, 14),
              child: compact
                  ? _compactBrand()
                  : Row(
                      children: [
                        _brandIcon(),
                        const SizedBox(width: 11),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                appName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.2,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.2,
                                  color: AppColors.text,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'v$appVersion  ·  Flutter',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textTertiary,
                                  letterSpacing: 0.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(compact ? 10 : 12, 2, 12, 12),
                children: [
                  for (final group in _groups) ...[
                    if (!compact)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 14, 10, 7),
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
              padding: EdgeInsets.fromLTRB(compact ? 10 : 14, 4, 14, 14),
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

  Widget _brandIcon() {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: Image.asset('assets/app.png', fit: BoxFit.contain),
    );
  }

  Widget _compactBrand() {
    return Center(child: _brandIcon());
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
            color: AppColors.green,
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
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: selected ? AppColors.sidebarSelected : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: Container(
            height: compact ? 42 : 38,
            padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 10),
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
                      size: 18,
                      color: selected ? AppColors.text : AppColors.textSecondary,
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
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      spec.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.2,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                        color: foreground,
                      ),
                    ),
                  ),
                  if (count != null)
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
    );
  }
}
