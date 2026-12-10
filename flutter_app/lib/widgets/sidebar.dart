import 'dart:async';

import 'package:flutter/material.dart' hide Text;

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../translation.dart';
import 'localized_text.dart';
import 'motion.dart';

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

  static const List<String> _groups = ['概览', '右键位置', '菜单来源', '更多'];

  static const double _expandedWidth = 236;
  static const double _collapsedWidth = 64;
  static const double _expandedItem = 35;
  static const double _collapsedItem = 35;
  static const double _groupExpanded = 26;
  static const double _groupCollapsed = 26;

  double get _itemHeight => collapsed ? _collapsedItem : _expandedItem;
  double get _groupHeight => collapsed ? _groupCollapsed : _groupExpanded;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 280),
      curve: Curves.easeInOutCubic,
      width: collapsed ? _collapsedWidth : _expandedWidth,
      decoration: BoxDecoration(
        color: AppColors.sidebar,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            SizedBox(height: 8),
            SizedBox(
              height: 38,
              child: Padding(
                padding: EdgeInsets.only(left: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _toggleButton(context),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(10, 2, 10, 10),
                child: _buildNav(),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: _PermissionFooter(
                collapsed: collapsed,
                dot: _permissionDot(context),
                card: _permissionCard(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toggleButton(BuildContext context) {
    return PressableScale(
      pressedScale: 0.92,
      child: Tooltip(
        message: translateForLocale(
          collapsed ? '展开侧栏' : '收起侧栏',
          Localizations.localeOf(context).languageCode,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(9),
            hoverColor: AppColors.cardMuted,
            child: SizedBox(
              width: 34,
              height: 30,
              child: Center(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 180),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    final curved = CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    );
                    return FadeTransition(
                      opacity: curved,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.86, end: 1).animate(curved),
                        child: child,
                      ),
                    );
                  },
                  child: Icon(
                    collapsed
                        ? Icons.keyboard_double_arrow_right_rounded
                        : Icons.keyboard_double_arrow_left_rounded,
                    key: ValueKey<bool>(collapsed),
                    size: 17,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNav() {
    final totalHeight = _contentHeight();
    return SizedBox(
      height: totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final group in _groups) ...[
                if (collapsed)
                  SizedBox(height: _groupHeight)
                else
                  SizedBox(
                    height: _groupHeight,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(10, 10, 10, 4),
                      child: Text(
                        group,
                        style: TextStyle(
                          fontSize: 10,
                          height: 1.2,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.5,
                          color: AppColors.textTertiary,
                        ),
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
                    collapsed: collapsed,
                    itemHeight: _itemHeight,
                    showUpdateDot: spec.section == NavSection.about &&
                        state.availableUpdate != null,
                    onTap: () => onSelect(spec.section),
                  ),
              ],
            ],
          ),
          AnimatedPositioned(
            duration: Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            left: 2,
            top: _indicatorTop(),
            width: 3,
            height: 18,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _contentHeight() {
    double height = 0;
    for (final group in _groups) {
      height += _groupHeight;
      final count = sectionSpecs.values
          .where((spec) => spec.group == group)
          .length;
      height += count * (_itemHeight + 1);
    }
    return height;
  }

  double _indicatorTop() {
    double y = 0;
    for (final group in _groups) {
      y += _groupHeight;
      for (final spec in sectionSpecs.values
          .where((spec) => spec.group == group)) {
        if (spec.section == state.section) {
          return y + (_itemHeight - 18) / 2;
        }
        y += _itemHeight + 1;
      }
    }
    return -30;
  }

  bool _shouldShowCount(NavSection section) {
    return section != NavSection.dashboard &&
        section != NavSection.settings &&
        section != NavSection.about;
  }

  Widget _permissionDot(BuildContext context) {
    final elevated = state.elevated;
    return Tooltip(
      message: translateForLocale(
        elevated ? '管理员权限' : '标准权限',
        Localizations.localeOf(context).languageCode,
      ),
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
      padding: EdgeInsets.fromLTRB(11, 9, 11, 9),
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
          SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  elevated ? '管理员权限' : '标准权限',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  elevated ? '系统级项目可修改' : '系统项目需提升权限',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.circle,
            size: 6,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}

class _PermissionFooter extends StatefulWidget {
  _PermissionFooter({
    required this.collapsed,
    required this.dot,
    required this.card,
  });

  final bool collapsed;
  final Widget dot;
  final Widget card;

  @override
  State<_PermissionFooter> createState() => _PermissionFooterState();
}

class _PermissionFooterState extends State<_PermissionFooter> {
  late bool _showCard;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _showCard = !widget.collapsed;
  }

  @override
  void didUpdateWidget(covariant _PermissionFooter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.collapsed == oldWidget.collapsed) return;
    if (widget.collapsed) {
      _timer?.cancel();
      if (_showCard) setState(() => _showCard = false);
      return;
    }
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: 300), () {
      if (mounted && !widget.collapsed) {
        setState(() => _showCard = true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: AnimatedSwitcher(
        duration: Duration(milliseconds: 180),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            alignment: Alignment.centerLeft,
            children: [
              ...previousChildren,
              if (currentChild != null) currentChild,
            ],
          );
        },
        transitionBuilder: (child, animation) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
              child: child,
            ),
          );
        },
        child: _showCard
            ? SizedBox(
                key: ValueKey<String>('permission-card'),
                width: double.infinity,
                child: widget.card,
              )
            : Align(
                key: ValueKey<String>('permission-dot'),
                alignment: Alignment.centerLeft,
                child: widget.dot,
              ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  _NavItem({
    required this.spec,
    required this.selected,
    required this.count,
    required this.collapsed,
    required this.itemHeight,
    required this.showUpdateDot,
    required this.onTap,
  });

  final SectionSpec spec;
  final bool selected;
  final int? count;
  final bool collapsed;
  final double itemHeight;
  final bool showUpdateDot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.text : AppColors.textSecondary;
    final content = Padding(
      padding: EdgeInsets.only(bottom: 1),
      child: SizedBox(
        height: itemHeight,
        child: PressableScale(
          pressedScale: 0.96,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(9),
              hoverColor: AppColors.cardMuted,
              child: AnimatedContainer(
                duration: Duration(milliseconds: 190),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.symmetric(horizontal: 9),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.sidebarSelected
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(
                          spec.icon,
                          size: 17,
                          color: foreground,
                        ),
                        if (showUpdateDot)
                          Positioned(
                            right: -3,
                            top: -2,
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: AppColors.accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: AnimatedOpacity(
                        duration: Duration(milliseconds: 190),
                        curve: Curves.easeOutCubic,
                        opacity: collapsed ? 0 : 1,
                        child: AnimatedDefaultTextStyle(
                          duration: Duration(milliseconds: 190),
                          curve: Curves.easeOutCubic,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.2,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                            color: foreground,
                          ),
                          child: Text(
                            spec.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    if (!collapsed && count != null)
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.card.withValues(alpha: 0.7)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w400,
                            color: selected
                                ? AppColors.textSecondary
                                : AppColors.textTertiary,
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
    );
    return collapsed
        ? Tooltip(
            message: translateForLocale(
              spec.label,
              Localizations.localeOf(context).languageCode,
            ),
            child: content,
          )
        : content;
  }
}
