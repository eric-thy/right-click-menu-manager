import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';

class EntriesPage extends StatefulWidget {
  const EntriesPage({super.key, required this.state});

  final AppState state;

  @override
  State<EntriesPage> createState() => _EntriesPageState();
}

class _EntriesPageState extends State<EntriesPage> {
  late final TextEditingController _searchController;

  AppState get state => widget.state;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: state.search);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spec = sectionSpecs[state.section]!;
    final base = state.baseEntries;
    final enabledCount = base.where((entry) => entry.enabled).length;
    final disabledCount = base.length - enabledCount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: spec.title,
            subtitle: '${spec.subtitle}  ·  ${base.length} 项',
            actions: [
              if (state.section == NavSection.custom)
                PressableScale(
                  child: FilledButton.tonalIcon(
                    onPressed: () => _showCustomDialog(context),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text('新建菜单项'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.card,
                      foregroundColor: AppColors.text,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
              IconActionButton(
                icon: Icons.refresh_rounded,
                tooltip: '重新扫描',
                busy: state.refreshing,
                onPressed: state.refresh,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              SegmentFilter(
                value: state.filter,
                onChanged: state.setFilter,
                counts: {
                  EntryFilter.all: base.length,
                  EntryFilter.enabled: enabledCount,
                  EntryFilter.disabled: disabledCount,
                },
              ),
              if (state.section == NavSection.fileTypes) ...[
                const SizedBox(width: 10),
                _FileTypePicker(state: state),
              ],
              const Spacer(),
              SearchBox(
                controller: _searchController,
                onChanged: state.setSearch,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Stack(
              children: [
                SurfaceCard(
                  padding: EdgeInsets.zero,
                  child: SmoothSwitcher(
                    child: KeyedSubtree(
                      key: ValueKey(
                        '${state.section}-${state.selectedFileType}',
                      ),
                      child: state.visibleEntries.isEmpty
                          ? EmptyState(
                              icon: state.section == NavSection.disabled
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.search_off_rounded,
                              title: state.search.trim().isEmpty
                                  ? '这里还没有可管理的项目'
                                  : '没有匹配的菜单项',
                              subtitle: state.search.trim().isEmpty
                                  ? '尝试刷新扫描，或切换到其他分类。'
                                  : '清空搜索条件或换一个关键词试试。',
                            )
                          : ListView.separated(
                              key: ValueKey(state.section),
                              padding: EdgeInsets.zero,
                              itemCount: state.visibleEntries.length,
                              separatorBuilder: (context, index) =>
                                  const Divider(
                                height: 1,
                                indent: 68,
                                endIndent: 14,
                              ),
                              itemBuilder: (context, index) {
                                final entry = state.visibleEntries[index];
                                return EntryTile(
                                  entry: entry,
                                  busy: state.busyIds.contains(entry.id),
                                  elevated: state.elevated,
                                  onToggle: () => _toggle(entry),
                                  onDetails: () =>
                                      _showDetails(context, entry),
                                );
                              },
                            ),
                    ),
                  ),
                ),
                if (state.fileTypeLoading)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.card.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        ),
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

  Future<void> _toggle(MenuEntry entry) async {
    final outcome = await state.toggle(entry);
    if (!mounted) return;
    if (outcome == ToggleOutcome.needsAdmin) {
      await _showAdminDialog(context);
    }
  }

  Future<void> _showAdminDialog(BuildContext context) async {
    final elevate = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('需要管理员权限'),
        content: const Text(
          '这个项目位于系统级位置。继续会以管理员身份重新启动应用，'
          'Windows 会显示 UAC 确认提示。',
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
              child: const Text('以管理员身份重启'),
            ),
          ),
        ],
      ),
    );
    if (elevate == true) {
      await state.elevate();
    }
  }

  Future<void> _showDetails(BuildContext context, MenuEntry entry) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _DetailsDialog(
        state: state,
        entry: entry,
        onToggle: () => _toggle(entry),
        onDeleted: () => Navigator.pop(context),
      ),
    );
  }

  Future<void> _showCustomDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _CustomEntryDialog(state: state),
    );
  }
}

class _FileTypePicker extends StatelessWidget {
  const _FileTypePicker({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final options = state.fileTypes;
    final selected = options.any((item) => item.key == state.selectedFileType)
        ? state.selectedFileType
        : (options.isEmpty ? null : options.first.key);
    return Container(
      height: 40,
      constraints: const BoxConstraints(maxWidth: 226),
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selected,
          isExpanded: true,
          icon: const Icon(Icons.expand_more_rounded, size: 16),
          style: const TextStyle(
            fontSize: 11.5,
            color: AppColors.text,
            fontFamily: 'Microsoft YaHei UI',
          ),
          hint: const Text('选择文件类型', style: TextStyle(fontSize: 11.5)),
          items: options
              .map(
                (option) => DropdownMenuItem<String>(
                  value: option.key,
                  child: Text(
                    option.display,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5),
                  ),
                ),
              )
              .toList(),
          onChanged: state.fileTypeLoading
              ? null
              : (value) {
                  if (value != null) state.loadFileType(value);
                },
        ),
      ),
    );
  }
}

class _DetailsDialog extends StatelessWidget {
  const _DetailsDialog({
    required this.state,
    required this.entry,
    required this.onToggle,
    required this.onDeleted,
  });

  final AppState state;
  final MenuEntry entry;
  final VoidCallback onToggle;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    final details = entry.details.isEmpty
        ? <DetailRow>[
            if (entry.scopeText.isNotEmpty)
              DetailRow(label: '作用范围', value: entry.scopeText),
            if (entry.technicalPath.isNotEmpty)
              DetailRow(label: '注册表路径', value: entry.technicalPath),
            if (entry.command.isNotEmpty)
              DetailRow(label: '命令', value: entry.command),
            if (entry.clsid.isNotEmpty)
              DetailRow(label: 'CLSID', value: entry.clsid),
            if (entry.packageDisplay.isNotEmpty)
              DetailRow(label: '应用包', value: entry.packageDisplay),
            if (entry.handlerPath.isNotEmpty)
              DetailRow(label: '处理器', value: entry.handlerPath),
            if (entry.vendorText.isNotEmpty)
              DetailRow(label: '发布者', value: entry.vendorText),
          ]
        : entry.details;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 620,
        constraints: const BoxConstraints(maxHeight: 680),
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
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 14, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EntryAvatar(entry: entry, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 5,
                          runSpacing: 4,
                          children: [
                            BadgeChip(
                              label: entry.kindLabel,
                              foreground: _kindColor(entry),
                              background: _kindBackground(entry),
                            ),
                            if (entry.isSystem)
                              const BadgeChip(
                                label: '系统',
                                foreground: AppColors.amber,
                                background: AppColors.amberSoft,
                              ),
                            if (entry.requiresAdmin)
                              const BadgeChip(
                                label: '需要管理员',
                                foreground: AppColors.amber,
                                background: AppColors.amberSoft,
                              ),
                            if (entry.isExternalDisabled)
                              const BadgeChip(
                                label: '外部禁用',
                                foreground: AppColors.red,
                                background: AppColors.redSoft,
                              ),
                          ],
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
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (entry.subtitle.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          entry.subtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    for (final row in details)
                      _DetailLine(row: row),
                    if (entry.disabledReason.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: AppColors.amberSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          entry.disabledReason,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.5,
                            color: AppColors.amber,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 18, 14),
              child: Row(
                children: [
                  if (entry.isCustom)
                    PressableScale(
                      child: TextButton.icon(
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('删除自定义菜单项'),
                              content: Text('确定删除「${entry.title}」吗？'),
                              actions: [
                                PressableScale(
                                  child: TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('取消'),
                                  ),
                                ),
                                PressableScale(
                                  child: FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('删除'),
                                  ),
                                ),
                              ],
                            ),
                          );
                          if (ok == true && context.mounted) {
                            final deleted = await state.deleteCustom(entry);
                            if (deleted && context.mounted) {
                              onDeleted();
                            }
                          }
                        },
                        icon: const Icon(Icons.delete_outline_rounded, size: 17),
                        label: const Text('删除'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.red,
                        ),
                      ),
                    ),
                  const Spacer(),
                  PressableScale(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('关闭'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  PressableScale(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(context);
                        onToggle();
                      },
                      child: Text(entry.enabled ? '禁用此项目' : '启用此项目'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _kindColor(MenuEntry entry) {
    if (entry.isModern) return AppColors.accent;
    if (entry.isShellExtension) return AppColors.purple;
    if (entry.isNewMenu) return AppColors.green;
    if (entry.isSendTo) return AppColors.amber;
    if (entry.isCustom) return AppColors.teal;
    if (entry.isOrphan) return AppColors.red;
    return AppColors.textSecondary;
  }

  Color _kindBackground(MenuEntry entry) {
    if (entry.isModern) return AppColors.accentSoft;
    if (entry.isShellExtension) return AppColors.purpleSoft;
    if (entry.isNewMenu) return AppColors.greenSoft;
    if (entry.isSendTo) return AppColors.amberSoft;
    if (entry.isCustom) return AppColors.tealSoft;
    if (entry.isOrphan) return AppColors.redSoft;
    return const Color(0xFFF0F2F5);
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.row});

  final DetailRow row;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 78,
            child: Text(
              row.label,
              style: const TextStyle(
                fontSize: 11,
                height: 1.5,
                color: AppColors.textTertiary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SelectableText(
              row.value,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: row.value));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('已复制到剪贴板')),
              );
            },
            borderRadius: BorderRadius.circular(5),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(
                Icons.copy_rounded,
                size: 13,
                color: AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomEntryDialog extends StatefulWidget {
  const _CustomEntryDialog({required this.state});

  final AppState state;

  @override
  State<_CustomEntryDialog> createState() => _CustomEntryDialogState();
}

class _CustomEntryDialogState extends State<_CustomEntryDialog> {
  final _label = TextEditingController();
  final _command = TextEditingController();
  final _icon = TextEditingController();
  String _scope = '*';
  bool _extended = false;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _label.dispose();
    _command.dispose();
    _icon.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 540,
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
                const Icon(Icons.add_circle_outline_rounded,
                    size: 20, color: AppColors.accent),
                const SizedBox(width: 8),
                Text(
                  '新建自定义菜单项',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: AppColors.textTertiary,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _fieldLabel('显示名称'),
            const SizedBox(height: 6),
            TextField(
              controller: _label,
              autofocus: true,
              decoration: const InputDecoration(hintText: '例如：用 VS Code 打开'),
            ),
            const SizedBox(height: 13),
            _fieldLabel('命令'),
            const SizedBox(height: 6),
            TextField(
              controller: _command,
              style: const TextStyle(fontSize: 12),
              decoration: const InputDecoration(
                hintText: 'C:\\Windows\\System32\\notepad.exe "%1"',
              ),
            ),
            const SizedBox(height: 13),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('作用位置'),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _scope,
                        isExpanded: true,
                        decoration: const InputDecoration(),
                        items: const [
                          DropdownMenuItem(value: '*', child: Text('所有文件')),
                          DropdownMenuItem(
                              value: 'Directory', child: Text('文件夹')),
                          DropdownMenuItem(
                            value: 'Directory\\Background',
                            child: Text('文件夹空白处'),
                          ),
                          DropdownMenuItem(value: 'Drive', child: Text('驱动器')),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _scope = value);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('图标（可选）'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _icon,
                        style: const TextStyle(fontSize: 12),
                        decoration: const InputDecoration(
                          hintText: 'exe 或 ico 路径',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            CheckboxListTile(
              value: _extended,
              onChanged: (value) =>
                  setState(() => _extended = value ?? false),
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                '仅在按住 Shift 时显示',
                style: TextStyle(fontSize: 12),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 4),
              Text(
                _error!,
                style: const TextStyle(fontSize: 11, color: AppColors.red),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                PressableScale(
                  child: TextButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                ),
                const SizedBox(width: 6),
                PressableScale(
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('创建'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
  }

  Future<void> _save() async {
    if (_label.text.trim().isEmpty || _command.text.trim().isEmpty) {
      setState(() => _error = '显示名称和命令都不能为空');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final ok = await widget.state.addCustom(
      scope: _scope,
      label: _label.text.trim(),
      command: _command.text.trim(),
      icon: _icon.text.trim(),
      extended: _extended,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }
}
