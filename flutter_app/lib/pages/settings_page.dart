import 'package:flutter/material.dart';

import '../app_state.dart';
import '../constants.dart';
import '../models.dart';
import '../theme.dart';
import '../update_service.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final elevated = state.elevated;
    final classic = state.scan?.classicMenu == true;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: '设置与备份',
                subtitle: '权限、右键菜单样式、恢复与本地数据',
                actions: [
                  IconActionButton(
                    icon: Icons.refresh_rounded,
                    tooltip: '重新扫描',
                    busy: state.refreshing,
                    onPressed: state.refresh,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const SectionLabel('权限'),
              SurfaceCard(
                child: _SettingsRow(
                  icon: elevated
                      ? Icons.verified_user_outlined
                      : Icons.shield_outlined,
                  iconColor: elevated ? AppColors.green : AppColors.textSecondary,
                  iconBackground:
                      elevated ? AppColors.greenSoft : const Color(0xFFF0F2F5),
                  title: elevated ? '管理员权限' : '标准权限',
                  subtitle: elevated
                      ? '可以修改 HKLM、全用户发送到等系统级项目'
                      : '系统级项目需要提升权限，普通项目仍可正常修改',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BadgeChip(
                        label: elevated ? '已提升' : '标准',
                        foreground:
                            elevated ? AppColors.green : AppColors.textSecondary,
                        background:
                            elevated ? AppColors.greenSoft : const Color(0xFFF0F2F5),
                      ),
                      if (!elevated) ...[
                        const SizedBox(width: 10),
                        FilledButton.tonal(
                          onPressed: () => _confirmElevate(context),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            backgroundColor: AppColors.text,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('提升'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const SectionLabel('右键菜单样式'),
              SurfaceCard(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    _SettingsChoice(
                      icon: Icons.auto_awesome_rounded,
                      iconColor: AppColors.accent,
                      iconBackground: AppColors.accentSoft,
                      title: 'Win11 现代菜单',
                      subtitle: '保留系统现代右键菜单和“显示更多选项”',
                      selected: !classic,
                      onTap: () => _setStyle(context, false),
                    ),
                    const Divider(height: 1, indent: 56, endIndent: 12),
                    _SettingsChoice(
                      icon: Icons.tune_rounded,
                      iconColor: AppColors.purple,
                      iconBackground: AppColors.purpleSoft,
                      title: '经典菜单',
                      subtitle: '使用传统完整右键菜单（需要重启资源管理器）',
                      selected: classic,
                      onTap: () => _setStyle(context, true),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const SectionLabel('资源管理器'),
              SurfaceCard(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    _SettingsRow(
                      icon: Icons.restart_alt_rounded,
                      iconColor: AppColors.amber,
                      iconBackground: AppColors.amberSoft,
                      title: '重启资源管理器',
                      subtitle: '菜单修改后若没有立即生效，可以用它刷新外壳',
                      trailing: TextButton(
                        onPressed: () => _confirmRestartExplorer(context),
                        child: const Text('重启'),
                      ),
                    ),
                    const Divider(height: 1, indent: 56, endIndent: 12),
                    _SettingsRow(
                      icon: Icons.folder_open_rounded,
                      iconColor: AppColors.teal,
                      iconBackground: AppColors.tealSoft,
                      title: '打开数据目录',
                      subtitle: '查看历史记录、注册表备份和 SendTo 备份',
                      trailing: TextButton(
                        onPressed: state.openDataFolder,
                        child: const Text('打开'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const SectionLabel('备份与恢复'),
              SurfaceCard(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 12, 10),
                      child: Row(
                        children: [
                          const Text(
                            '当前由本工具记录的修改',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.text,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${state.scan?.activeChanges ?? 0} 项',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, indent: 14, endIndent: 14),
                    _SettingsRow(
                      icon: Icons.undo_rounded,
                      iconColor: AppColors.textSecondary,
                      iconBackground: const Color(0xFFF0F2F5),
                      title: '撤销上一次修改',
                      subtitle: '回滚最近的一次菜单开关',
                      trailing: TextButton(
                        onPressed: (state.scan?.activeChanges ?? 0) == 0
                            ? null
                            : () => state.undo(),
                        child: const Text('撤销'),
                      ),
                    ),
                    const Divider(height: 1, indent: 56, endIndent: 12),
                    _SettingsRow(
                      icon: Icons.restore_rounded,
                      iconColor: AppColors.red,
                      iconBackground: AppColors.redSoft,
                      title: '恢复全部修改',
                      subtitle: '撤销本工具记录的所有修改，不卸载任何软件',
                      trailing: TextButton(
                        onPressed: () => _confirmRestore(context),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.red,
                        ),
                        child: const Text('全部恢复'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const SectionLabel('关于与更新'),
              SurfaceCard(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    _SettingsRow(
                      icon: Icons.info_outline_rounded,
                      iconColor: AppColors.accent,
                      iconBackground: AppColors.accentSoft,
                      title: '右键菜单管理器',
                      subtitle: 'v$appVersion  ·  $appLicense  ·  Windows',
                      trailing: TextButton(
                        onPressed: () =>
                            state.selectSection(NavSection.about),
                        child: const Text('关于'),
                      ),
                    ),
                    const Divider(height: 1, indent: 56, endIndent: 12),
                    _SettingsRow(
                      icon: Icons.system_update_alt_rounded,
                      iconColor: AppColors.green,
                      iconBackground: AppColors.greenSoft,
                      title: '检查更新',
                      subtitle: state.availableUpdate == null
                          ? '当前版本 v$appVersion'
                          : '发现 ${state.availableUpdate!.tag}',
                      trailing: TextButton(
                        onPressed: state.checkingUpdate
                            ? null
                            : () => _checkUpdate(context),
                        child: state.checkingUpdate
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('检查'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                '本工具只修改右键菜单注册项，不修改文件关联、默认应用或系统服务。'
                ' 签名与 SmartScreen 说明见“关于”。',
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.55,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmElevate(BuildContext context) async {
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('以管理员身份重启'),
        content: const Text(
          '提升权限后可以修改系统级右键菜单。Windows 会显示 UAC 确认提示。',
        ),
        actions: [
          PressableScale(
            child: TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消'),
            ),
          ),
          PressableScale(
            child: FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('继续'),
            ),
          ),
        ],
      ),
    );
    if (go == true) await state.elevate();
  }

  Future<void> _setStyle(BuildContext context, bool classic) async {
    if ((state.scan?.classicMenu == true) == classic) return;
    final changed = await state.setClassicMenu(classic);
    if (!context.mounted || !changed) return;
    final restart = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('需要重启资源管理器'),
        content: const Text('菜单样式已切换，重启资源管理器后才会生效。'),
        actions: [
          PressableScale(
            child: TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('稍后'),
            ),
          ),
          PressableScale(
            child: FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('立即重启'),
            ),
          ),
        ],
      ),
    );
    if (restart == true) await state.restartExplorer();
  }

  Future<void> _confirmRestartExplorer(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重启资源管理器'),
        content: const Text(
          '资源管理器会短暂关闭并自动恢复，当前打开的文件夹窗口会被关闭。',
        ),
        actions: [
          PressableScale(
            child: TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消'),
            ),
          ),
          PressableScale(
            child: FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('重启'),
            ),
          ),
        ],
      ),
    );
    if (ok == true) await state.restartExplorer();
  }

  Future<void> _confirmRestore(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('恢复全部修改'),
        content: const Text(
          '将撤销本工具记录的所有右键菜单修改，恢复到修改前的状态。'
          ' 这不会卸载任何软件。',
        ),
        actions: [
          PressableScale(
            child: TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消'),
            ),
          ),
          PressableScale(
            child: FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('恢复全部'),
            ),
          ),
        ],
      ),
    );
    if (ok == true) await state.restoreAll();
  }

  Future<void> _checkUpdate(BuildContext context) async {
    await state.checkUpdates();
    if (!context.mounted) return;
    if (state.availableUpdate != null) {
      showDialog<void>(
        context: context,
        builder: (context) => UpdateAvailableDialog(
          state: state,
          info: state.availableUpdate!,
        ),
      );
    }
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.45,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PressableScale(child: trailing),
        ],
      ),
    );
  }
}

class _SettingsChoice extends StatelessWidget {
  const _SettingsChoice({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      pressedScale: 0.98,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 10.5,
                        height: 1.45,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.accent : Colors.transparent,
                  border: Border.all(
                    color: selected ? AppColors.accent : AppColors.border,
                    width: 1.4,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check_rounded,
                        size: 12, color: Colors.white)
                    : null,
              ),
            ],
          ),
        ),
      ),
    ),
  );
  }
}

class UpdateAvailableDialog extends StatelessWidget {
  const UpdateAvailableDialog({
    super.key,
    required this.state,
    required this.info,
  });

  final AppState state;
  final UpdateInfo info;

  @override
  Widget build(BuildContext context) {
    final tag = info.tag;
    final notes = info.notes.trim();
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 650),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x26000000),
              blurRadius: 40,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.system_update_alt_rounded,
                    color: AppColors.accent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '发现新版本 $tag',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '当前版本 v$appVersion',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: AppColors.textTertiary,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (notes.isEmpty)
              const Text(
                '这个版本没有附带更新说明，可以打开发布页查看详情。',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              )
            else
              Flexible(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F7F9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      notes,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.6,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                PressableScale(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('稍后'),
                  ),
                ),
                const SizedBox(width: 6),
                PressableScale(
                  child: FilledButton(
                    onPressed: () {
                      state.openExternal(info.url);
                    },
                    child: const Text('打开发布页'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
