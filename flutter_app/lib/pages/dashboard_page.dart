import 'package:flutter/material.dart' hide Text;

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../translation.dart';
import '../widgets/common.dart';
import '../widgets/localized_text.dart';
import '../widgets/motion.dart';

class DashboardPage extends StatelessWidget {
  DashboardPage({super.key, required this.state});

  final AppState state;

  static const _shortcuts = [
    NavSection.files,
    NavSection.folders,
    NavSection.modern,
    NavSection.classic,
    NavSection.newMenu,
    NavSection.sendTo,
    NavSection.shellExtensions,
    NavSection.custom,
  ];

  void _open(NavSection section, [EntryFilter filter = EntryFilter.all]) {
    state.setSearch('');
    state.setFilter(filter);
    state.selectSection(section);
  }

  @override
  Widget build(BuildContext context) {
    final total = state.allEntries.length;
    final enabled = state.enabledCount;
    final history = state.history.take(5).toList();
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final language = Localizations.localeOf(context).languageCode;
    final statHeight = 104 + 40 * scale;
    final rowHeight = 30 + 24 * scale;
    final panelHeight = rowHeight * 5 + 66;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                title: '仪表盘',
                subtitle: '右键菜单总览与最近更改',
                actions: [
                  FilledButton.icon(
                    onPressed: state.refreshing ? null : state.refresh,
                    style: FilledButton.styleFrom(
                      shape: const StadiumBorder(),
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    ),
                    icon: state.refreshing
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded, size: 19),
                    label: const Text('重新扫描'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: statHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 2, child: _overview(total)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _Stat(
                        label: '已启用',
                        count: enabled,
                        total: total,
                        color: AppColors.green,
                        icon: Icons.check_circle_outline_rounded,
                        onTap: () => _open(NavSection.all, EntryFilter.enabled),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _Stat(
                        label: '已禁用',
                        count: total - enabled,
                        total: total,
                        color: AppColors.accent,
                        icon: Icons.block_rounded,
                        onTap: () => _open(NavSection.disabled),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: panelHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 6, child: _history(history, rowHeight)),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: _quickAccess(language)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _backups(),
              const SizedBox(height: 16),
              Text(
                '本工具专注于右键菜单注册项。系统级项目将以锁标识，提升管理员权限后可修改。',
                style: TextStyle(fontSize: 11.5, color: AppColors.textTertiary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _overview(int total) => SurfaceCard(
    radius: 28,
    padding: EdgeInsets.zero,
    onTap: () => _open(NavSection.all),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: FractionallySizedBox(
            widthFactor: .39,
            heightFactor: 1,
            child: CustomPaint(
              painter: _Backdrop(AppColors.accentSoft),
              child: Center(
                child: Image.asset('assets/app.png', width: 88, height: 88),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Heading(Icons.layers_outlined, '全部项目'),
              _Value(total),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.desktop_windows_outlined,
                    size: 15,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    state.scan?.classicMenu == true ? '经典菜单' : '现代菜单',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
  Widget _history(List<HistoryItem> history, double rowHeight) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Heading(Icons.history_rounded, '最近更改'),
        const SizedBox(height: 10),
        if (history.isEmpty)
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 40,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '还没有通过本工具修改过菜单项',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        for (final (i, item) in history.indexed)
          Container(
            height: rowHeight,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: i.isEven ? AppColors.cardMuted : null,
            ),
            child: Row(
              children: [
                Icon(
                  item.undone ? Icons.undo_rounded : Icons.restore_rounded,
                  color: item.undone
                      ? AppColors.textTertiary
                      : AppColors.accent,
                  size: 19,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5, height: 1.35),
                      ),
                      Text(
                        item.time,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.35,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  item.status,
                  style: TextStyle(
                    fontSize: 11,
                    color: item.undone
                        ? AppColors.textTertiary
                        : AppColors.green,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
  Widget _quickAccess(String language) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Heading(Icons.widgets_outlined, '快捷入口'),
        const SizedBox(height: 10),
        for (var i = 0; i < _shortcuts.length; i += 2) ...[
          if (i != 0) const SizedBox(height: 8),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _shortcut(_shortcuts[i], language),
                const SizedBox(width: 8),
                _shortcut(_shortcuts[i + 1], language),
              ],
            ),
          ),
        ],
      ],
    ),
  );
  Widget _backups() => SurfaceCard(
    padding: const EdgeInsets.all(18),
    child: Row(
      children: [
        CircleAvatar(
          backgroundColor: AppColors.greenSoft,
          child: Icon(
            Icons.verified_user_outlined,
            size: 21,
            color: AppColors.green,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '每一项修改都被记录，可以撤销或全部恢复',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                '当前有 ${state.scan?.activeChanges ?? 0} 项由本工具记录的修改。'
                ' 不删除原命令，不卸载软件，不修改默认应用关联。',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.tonal(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.cardMuted,
            foregroundColor: AppColors.text,
            shape: const StadiumBorder(),
          ),
          onPressed: () => state.selectSection(NavSection.settings),
          child: const Text('查看备份'),
        ),
      ],
    ),
  );
  Widget _shortcut(NavSection section, String language) {
    final spec = sectionSpecs[section]!;
    final label = switch (section) {
      NavSection.modern => '现代菜单',
      NavSection.custom => '自定义',
      _ => spec.label,
    };
    return Expanded(
      child: PressableScale(
        child: Tooltip(
          message: translateForLocale(spec.title, language),
          child: Material(
            color: AppColors.cardMuted,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => _open(section),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(spec.icon, color: AppColors.textSecondary, size: 19),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${state.countFor(section)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textTertiary,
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
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.icon, this.label, {this.color});
  final IconData icon;
  final String label;
  final Color? color;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 19, color: color ?? AppColors.textSecondary),
      const SizedBox(width: 8),
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              height: 1.25,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ],
  );
}

class _Value extends StatelessWidget {
  const _Value(this.value);
  final int value;
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      '$value',
      style: const TextStyle(
        fontSize: 34,
        height: 1.1,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final int count;
  final int total;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ratio = total > 0 ? count / total : 0.0;
    return SurfaceCard(
      radius: 28,
      padding: const EdgeInsets.all(20),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _Heading(icon, label, color: color),
          _Value(count),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: ratio,
                  color: color,
                  backgroundColor: AppColors.cardMuted,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                total == 0 ? '—' : '${(100 * ratio).round()}%',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Backdrop extends CustomPainter {
  const _Backdrop(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(w, 0)
        ..lineTo(.12 * w, 0)
        ..cubicTo(.19 * w, .18 * h, -.12 * w, .24 * h, .06 * w, .48 * h)
        ..cubicTo(.2 * w, .66 * h, -.02 * w, .8 * h, .28 * w, h)
        ..lineTo(w, h)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Backdrop oldDelegate) => color != oldDelegate.color;
}
