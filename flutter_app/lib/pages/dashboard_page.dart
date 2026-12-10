import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final scan = state.scan;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: '仪表盘',
                subtitle: '右键菜单总览与最近更改',
                actions: [
                  IconActionButton(
                    icon: Icons.refresh_rounded,
                    tooltip: '重新扫描右键菜单',
                    busy: state.refreshing,
                    onPressed: state.refresh,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = ((constraints.maxWidth - 30) / 4)
                      .clamp(150.0, 260.0);
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: MiniStatCard(
                          icon: Icons.layers_rounded,
                          color: AppColors.accent,
                          background: AppColors.accentSoft,
                          label: '全部项目',
                          value: '${scan?.entries.length ?? 0}',
                          onTap: () => state.selectSection(NavSection.all),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: MiniStatCard(
                          icon: Icons.check_circle_outline_rounded,
                          color: AppColors.green,
                          background: AppColors.greenSoft,
                          label: '已启用',
                          value: '${scan?.enabledCount ?? 0}',
                          onTap: () {
                            state.setFilter(EntryFilter.enabled);
                            state.selectSection(NavSection.all);
                          },
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: MiniStatCard(
                          icon: Icons.block_rounded,
                          color: AppColors.red,
                          background: AppColors.redSoft,
                          label: '已禁用',
                          value: '${scan?.disabledCount ?? 0}',
                          onTap: () => state.selectSection(NavSection.disabled),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: MiniStatCard(
                          icon: Icons.auto_awesome_rounded,
                          color: AppColors.purple,
                          background: AppColors.purpleSoft,
                          label: 'Win11 现代菜单',
                          value: '${scan?.modernCount ?? 0}',
                          onTap: () => state.selectSection(NavSection.modern),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionLabel('最近更改'),
                        SurfaceCard(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: state.history.isEmpty
                              ? const _EmptyHistory()
                              : Column(
                                  children: [
                                    for (var i = 0;
                                        i < state.history.take(5).length;
                                        i++) ...[
                                      _HistoryRow(
                                        item: state.history[i],
                                        showDivider:
                                            i < state.history.take(5).length - 1,
                                      ),
                                    ],
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionLabel('快捷入口'),
                        SurfaceCard(
                          padding: const EdgeInsets.all(12),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _QuickChip(
                                icon: Icons.insert_drive_file_outlined,
                                label: '文件',
                                onTap: () =>
                                    state.selectSection(NavSection.files),
                              ),
                              _QuickChip(
                                icon: Icons.folder_outlined,
                                label: '文件夹',
                                onTap: () =>
                                    state.selectSection(NavSection.folders),
                              ),
                              _QuickChip(
                                icon: Icons.auto_awesome_rounded,
                                label: '现代菜单',
                                onTap: () =>
                                    state.selectSection(NavSection.modern),
                              ),
                              _QuickChip(
                                icon: Icons.extension_outlined,
                                label: 'Shell 扩展',
                                onTap: () => state
                                    .selectSection(NavSection.shellExtensions),
                              ),
                              _QuickChip(
                                icon: Icons.note_add_outlined,
                                label: '新建菜单',
                                onTap: () =>
                                    state.selectSection(NavSection.newMenu),
                              ),
                              _QuickChip(
                                icon: Icons.send_outlined,
                                label: '发送到',
                                onTap: () =>
                                    state.selectSection(NavSection.sendTo),
                              ),
                              _QuickChip(
                                icon: Icons.edit_note_rounded,
                                label: '自定义',
                                onTap: () =>
                                    state.selectSection(NavSection.custom),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const SectionLabel('安全与可逆性'),
              SurfaceCard(
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.greenSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.verified_user_outlined,
                        size: 20,
                        color: AppColors.green,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '每一项修改都被记录，可以撤销或全部恢复',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '当前有 ${state.scan?.activeChanges ?? 0} 项由本工具记录的修改。'
                            ' 不删除原命令，不卸载软件，不修改默认应用关联。',
                            style: const TextStyle(
                              fontSize: 11.5,
                              height: 1.55,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    PressableScale(
                      child: TextButton(
                        onPressed: () =>
                            state.selectSection(NavSection.settings),
                        child: const Text('查看备份'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                '本工具专注于右键菜单注册项。系统级项目将以锁标识，提升管理员权限后可修改。',
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.5,
                  color: AppColors.textTertiary.withValues(alpha: 0.92),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.item, required this.showDivider});

  final HistoryItem item;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: item.undone
                      ? const Color(0xFFF1F2F4)
                      : AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  item.undone
                      ? Icons.undo_rounded
                      : Icons.history_rounded,
                  size: 14,
                  color: item.undone
                      ? AppColors.textTertiary
                      : AppColors.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.time}  ·  ${item.status}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(height: 1, indent: 54, endIndent: 16),
      ],
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Row(
        children: [
          Icon(Icons.history_rounded, size: 18, color: AppColors.textTertiary),
          SizedBox(width: 9),
          Text(
            '还没有通过本工具修改过菜单项',
            style: TextStyle(fontSize: 11.5, color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      pressedScale: 0.96,
      child: Material(
        color: const Color(0xFFF5F6F8),
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
