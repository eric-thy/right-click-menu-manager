import 'package:flutter/material.dart' hide Text;

import '../models.dart';
import '../theme.dart';
import '../translation.dart';
import 'localized_text.dart';
import 'motion.dart';

class SurfaceCard extends StatelessWidget {
  SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 16,
    this.color,
    this.onTap,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final VoidCallback? onTap;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    final card = Material(
      color: color ?? AppColors.card,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: clipBehavior,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        hoverColor: AppColors.cardMuted,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Color(0x05000000),
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: content,
        ),
      ),
    );
    if (onTap == null) return card;
    return PressableScale(pressedScale: 0.988, child: card);
  }
}

class PageHeader extends StatelessWidget {
  PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.actions = const <Widget>[],
    this.leading,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String subtitle;
  final List<Widget> actions;
  final Widget? leading;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leading != null) ...[leading!, SizedBox(width: 14)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                SizedBox(height: 5),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),
          if (actions.isNotEmpty) ...[
            SizedBox(width: 16),
            Wrap(spacing: 8, children: actions),
          ],
        ],
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 2, bottom: 8),
      child: Row(
        children: [
          Text(
            text,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
          ),
          if (trailing != null) ...[Spacer(), trailing!],
        ],
      ),
    );
  }
}

class IconActionButton extends StatelessWidget {
  IconActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.busy = false,
    this.background,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool busy;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      child: Tooltip(
        message: translateForLocale(
          tooltip,
          Localizations.localeOf(context).languageCode,
        ),
        child: Material(
          color: background ?? AppColors.card,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(12),
            hoverColor: AppColors.cardMuted,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Center(
                child: busy
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(icon, size: 19, color: AppColors.textSecondary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SearchBox extends StatelessWidget {
  SearchBox({
    super.key,
    required this.controller,
    required this.onChanged,
    this.width = 250,
    this.hintText = '搜索菜单、命令或 CLSID',
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final double width;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 40,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: TextStyle(fontSize: 12.5),
        decoration: InputDecoration(
          hintText: translateForLocale(
            hintText,
            Localizations.localeOf(context).languageCode,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 18,
            color: AppColors.textTertiary,
          ),
          prefixIconConstraints: BoxConstraints(minWidth: 38),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: translateForLocale(
                    '清空',
                    Localizations.localeOf(context).languageCode,
                  ),
                  icon: Icon(Icons.close_rounded, size: 16),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
          contentPadding: EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }
}

class SegmentFilter extends StatelessWidget {
  SegmentFilter({
    super.key,
    required this.value,
    required this.onChanged,
    this.counts,
  });

  final EntryFilter value;
  final ValueChanged<EntryFilter> onChanged;
  final Map<EntryFilter, int>? counts;

  @override
  Widget build(BuildContext context) {
    final labels = {
      EntryFilter.all: '全部',
      EntryFilter.enabled: '已启用',
      EntryFilter.disabled: '已禁用',
    };
    return Container(
      padding: EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.cardMuted,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: labels.entries.map((item) {
          final selected = value == item.key;
          final count = counts?[item.key];
          return Padding(
            padding: EdgeInsets.only(right: 2),
            child: PressableScale(
              pressedScale: 0.96,
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  onTap: () => onChanged(item.key),
                  borderRadius: BorderRadius.circular(9),
                  hoverColor: Color(0x0F000000),
                  child: AnimatedContainer(
                    duration: Motion.normal,
                    curve: Motion.smooth,
                    padding: EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.card : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: Color(0x0D000000),
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ]
                          : null,
                    ),
                    child: AnimatedDefaultTextStyle(
                      duration: Motion.normal,
                      curve: Motion.smooth,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                        color: selected
                            ? AppColors.text
                            : AppColors.textSecondary,
                      ),
                      child: Text(
                        count == null
                            ? translateForLocale(
                                item.value,
                                Localizations.localeOf(context).languageCode,
                              )
                            : '${translateForLocale(item.value, Localizations.localeOf(context).languageCode)}  $count',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class BadgeChip extends StatelessWidget {
  BadgeChip({
    super.key,
    required this.label,
    this.foreground,
    this.background,
    this.icon,
    this.small = true,
  });

  final String label;
  final Color? foreground;
  final Color? background;
  final IconData? icon;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 8,
        vertical: small ? 2.5 : 4,
      ),
      decoration: BoxDecoration(
        color: background ?? AppColors.cardMuted,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: small ? 11 : 13, color: foreground ?? AppColors.textSecondary),
            SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: small ? 9.5 : 11,
              height: 1.25,
              fontWeight: FontWeight.w600,
              color: foreground ?? AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class EntryAvatar extends StatelessWidget {
  EntryAvatar({super.key, required this.entry, this.size = 42});

  final MenuEntry entry;
  final double size;

  IconData get _icon {
    if (entry.isModern) return Icons.auto_awesome_rounded;
    if (entry.isShellExtension) return Icons.extension_rounded;
    if (entry.isNewMenu) return Icons.note_add_rounded;
    if (entry.isSendTo) return Icons.send_rounded;
    if (entry.isCustom) return Icons.edit_note_rounded;
    if (entry.isOrphan) return Icons.link_off_rounded;
    if (entry.isClassic) return Icons.tune_rounded;
    return Icons.widgets_rounded;
  }

  (Color, Color) get _colors {
    if (entry.isModern) return (AppColors.accent, AppColors.accentSoft);
    if (entry.isShellExtension) return (AppColors.purple, AppColors.purpleSoft);
    if (entry.isNewMenu) return (AppColors.green, AppColors.greenSoft);
    if (entry.isSendTo) return (AppColors.amber, AppColors.amberSoft);
    if (entry.isCustom) return (AppColors.teal, AppColors.tealSoft);
    if (entry.isOrphan) return (AppColors.red, AppColors.redSoft);
    return (AppColors.textSecondary, AppColors.cardMuted);
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.$2,
        borderRadius: BorderRadius.circular(size * 0.27),
      ),
      child: Center(
        child: Icon(_icon, size: size * 0.46, color: colors.$1),
      ),
    );
  }
}

class EntryTile extends StatelessWidget {
  EntryTile({
    super.key,
    required this.entry,
    required this.busy,
    required this.elevated,
    required this.onToggle,
    required this.onDetails,
  });

  final MenuEntry entry;
  final bool busy;
  final bool elevated;
  final VoidCallback onToggle;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final badgeColors = _badgeColors(entry);
    final locked = entry.requiresAdmin && !elevated;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onDetails,
        hoverColor: AppColors.cardMuted,
        splashColor: Color(0x0D3F6BF3),
        highlightColor: Colors.transparent,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            children: [
              EntryAvatar(entry: entry),
              SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            entry.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.3,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        SizedBox(width: 7),
                        if (entry.kindLabel.isNotEmpty)
                          BadgeChip(
                            label: entry.kindLabel,
                            foreground: badgeColors.$1,
                            background: badgeColors.$2,
                          ),
                        if (entry.isExternalDisabled) ...[
                          SizedBox(width: 5),
                          BadgeChip(
                            label: '外部禁用',
                            foreground: AppColors.amber,
                            background: AppColors.amberSoft,
                          ),
                        ],
                        if (entry.isCustom) ...[
                          SizedBox(width: 5),
                          BadgeChip(
                            label: '可删除',
                            foreground: AppColors.teal,
                            background: AppColors.tealSoft,
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        if (entry.requiresAdmin) ...[
                          Icon(
                            Icons.shield_outlined,
                            size: 12,
                            color: locked
                                ? AppColors.amber
                                : AppColors.textTertiary,
                          ),
                          SizedBox(width: 4),
                        ],
                        Expanded(
                          child: Text(
                            entry.subtitle.isEmpty
                                ? entry.scopeText
                                : entry.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.3,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12),
              if (busy)
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Transform.scale(
                  scale: 0.78,
                  alignment: Alignment.centerRight,
                  child: Switch(
                    value: entry.enabled,
                    onChanged: (_) => onToggle(),
                  ),
                ),
              SizedBox(width: 2),
              Tooltip(
                message: translateForLocale(
                  '详细信息',
                  Localizations.localeOf(context).languageCode,
                ),
                child: IconButton(
                  onPressed: onDetails,
                  icon: Icon(
                    Icons.more_horiz_rounded,
                    size: 18,
                    color: AppColors.textTertiary,
                  ),
                  splashRadius: 18,
                  constraints: BoxConstraints.tightFor(
                    width: 30,
                    height: 30,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (Color, Color) _badgeColors(MenuEntry entry) {
    if (entry.isModern) return (AppColors.accent, AppColors.accentSoft);
    if (entry.isShellExtension) return (AppColors.purple, AppColors.purpleSoft);
    if (entry.isNewMenu) return (AppColors.green, AppColors.greenSoft);
    if (entry.isSendTo) return (AppColors.amber, AppColors.amberSoft);
    if (entry.isCustom) return (AppColors.teal, AppColors.tealSoft);
    if (entry.isOrphan) return (AppColors.red, AppColors.redSoft);
    return (AppColors.textSecondary, AppColors.cardMuted);
  }
}

class EmptyState extends StatelessWidget {
  EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 56, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.cardMuted,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(icon, color: AppColors.textTertiary, size: 25),
            ),
            SizedBox(height: 14),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 5),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class MiniStatCard extends StatelessWidget {
  MiniStatCard({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 19, color: color),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    height: 1.05,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                    color: AppColors.text,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
