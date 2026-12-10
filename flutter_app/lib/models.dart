import 'package:flutter/material.dart';

enum NavSection {
  dashboard,
  all,
  files,
  folders,
  background,
  drives,
  desktop,
  fileTypes,
  modern,
  classic,
  shellExtensions,
  newMenu,
  sendTo,
  custom,
  disabled,
  settings,
  about,
}

class SectionSpec {
  const SectionSpec({
    required this.section,
    required this.label,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.group,
  });

  final NavSection section;
  final String label;
  final String title;
  final String subtitle;
  final IconData icon;
  final String group;

  bool get isEntryPage =>
      section != NavSection.dashboard &&
      section != NavSection.settings &&
      section != NavSection.about;
}

const Map<NavSection, SectionSpec> sectionSpecs = {
  NavSection.dashboard: SectionSpec(
    section: NavSection.dashboard,
    label: '仪表盘',
    title: '仪表盘',
    subtitle: '右键菜单总览与最近更改',
    icon: Icons.grid_view_rounded,
    group: '概览',
  ),
  NavSection.all: SectionSpec(
    section: NavSection.all,
    label: '全部项目',
    title: '全部项目',
    subtitle: '当前账户和系统里可发现的全部右键菜单',
    icon: Icons.layers_rounded,
    group: '概览',
  ),
  NavSection.disabled: SectionSpec(
    section: NavSection.disabled,
    label: '已禁用',
    title: '已禁用项目',
    subtitle: '由本工具或外部策略关闭的菜单项',
    icon: Icons.block_rounded,
    group: '概览',
  ),
  NavSection.files: SectionSpec(
    section: NavSection.files,
    label: '文件',
    title: '文件右键菜单',
    subtitle: '作用于文件、文档和文件类型的菜单项',
    icon: Icons.insert_drive_file_outlined,
    group: '右键位置',
  ),
  NavSection.folders: SectionSpec(
    section: NavSection.folders,
    label: '文件夹',
    title: '文件夹右键菜单',
    subtitle: '作用于文件夹、目录和库的菜单项',
    icon: Icons.folder_outlined,
    group: '右键位置',
  ),
  NavSection.background: SectionSpec(
    section: NavSection.background,
    label: '文件夹空白处',
    title: '文件夹空白处菜单',
    subtitle: '在文件夹内部空白区域右键时显示',
    icon: Icons.crop_square_rounded,
    group: '右键位置',
  ),
  NavSection.drives: SectionSpec(
    section: NavSection.drives,
    label: '驱动器',
    title: '驱动器右键菜单',
    subtitle: '在磁盘、分区和移动设备上显示',
    icon: Icons.storage_rounded,
    group: '右键位置',
  ),
  NavSection.desktop: SectionSpec(
    section: NavSection.desktop,
    label: '桌面',
    title: '桌面右键菜单',
    subtitle: '在桌面空白区域右键时显示',
    icon: Icons.desktop_windows_outlined,
    group: '右键位置',
  ),
  NavSection.fileTypes: SectionSpec(
    section: NavSection.fileTypes,
    label: '按文件类型',
    title: '按文件类型查看',
    subtitle: '只显示某个扩展名或文件类型专属的命令',
    icon: Icons.category_outlined,
    group: '右键位置',
  ),
  NavSection.modern: SectionSpec(
    section: NavSection.modern,
    label: 'Win11 现代菜单',
    title: 'Win11 现代菜单',
    subtitle: '来自 Appx 清单和 IExplorerCommand 的现代命令',
    icon: Icons.auto_awesome_rounded,
    group: '菜单来源',
  ),
  NavSection.classic: SectionSpec(
    section: NavSection.classic,
    label: '经典菜单',
    title: '经典菜单命令',
    subtitle: '来自注册表 shell verb 的传统命令',
    icon: Icons.tune_rounded,
    group: '菜单来源',
  ),
  NavSection.shellExtensions: SectionSpec(
    section: NavSection.shellExtensions,
    label: 'Shell 扩展',
    title: 'Shell 扩展处理器',
    subtitle: '通过 ContextMenuHandlers 注入的第三方扩展',
    icon: Icons.extension_outlined,
    group: '菜单来源',
  ),
  NavSection.newMenu: SectionSpec(
    section: NavSection.newMenu,
    label: '新建菜单',
    title: '新建菜单',
    subtitle: '右键“新建”子菜单中的文件类型',
    icon: Icons.note_add_outlined,
    group: '菜单来源',
  ),
  NavSection.sendTo: SectionSpec(
    section: NavSection.sendTo,
    label: '发送到',
    title: '发送到菜单',
    subtitle: '“发送到”目录中的快捷方式',
    icon: Icons.send_outlined,
    group: '菜单来源',
  ),
  NavSection.custom: SectionSpec(
    section: NavSection.custom,
    label: '自定义项目',
    title: '自定义菜单项',
    subtitle: '由你创建、随时可以删除的右键命令',
    icon: Icons.edit_note_rounded,
    group: '菜单来源',
  ),
  NavSection.settings: SectionSpec(
    section: NavSection.settings,
    label: '设置与备份',
    title: '设置与备份',
    subtitle: '权限、菜单样式、恢复与数据目录',
    icon: Icons.tune_rounded,
    group: '更多',
  ),
  NavSection.about: SectionSpec(
    section: NavSection.about,
    label: '关于',
    title: '关于',
    subtitle: '版本、更新与开源信息',
    icon: Icons.info_outline_rounded,
    group: '更多',
  ),
};

enum EntryFilter { all, enabled, disabled }

class DetailRow {
  const DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  factory DetailRow.fromJson(Map<String, dynamic> json) {
    return DetailRow(
      label: (json['label'] ?? '').toString(),
      value: (json['value'] ?? '').toString(),
    );
  }
}

class MenuEntry {
  const MenuEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.kind,
    required this.kinds,
    required this.badge,
    required this.enabled,
    required this.requiresAdmin,
    required this.isSystem,
    required this.isOrphan,
    required this.isCustom,
    required this.isAvailable,
    required this.scopeText,
    required this.technicalPath,
    required this.command,
    required this.clsid,
    required this.packageDisplay,
    required this.handlerPath,
    required this.disabledReason,
    required this.isExternalDisabled,
    required this.vendorText,
    required this.actionHint,
    required this.iconLetter,
    required this.types,
    required this.details,
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String kind;
  final List<String> kinds;
  final String badge;
  final bool enabled;
  final bool requiresAdmin;
  final bool isSystem;
  final bool isOrphan;
  final bool isCustom;
  final bool isAvailable;
  final String scopeText;
  final String technicalPath;
  final String command;
  final String clsid;
  final String packageDisplay;
  final String handlerPath;
  final String disabledReason;
  final bool isExternalDisabled;
  final String vendorText;
  final String actionHint;
  final String iconLetter;
  final List<String> types;
  final List<DetailRow> details;

  factory MenuEntry.fromJson(Map<String, dynamic> json) {
    List<String> stringList(Object? value) {
      if (value is List) {
        return value.map((item) => item.toString()).toList(growable: false);
      }
      return const <String>[];
    }

    return MenuEntry(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      kind: (json['kind'] ?? '').toString(),
      kinds: stringList(json['kinds']),
      badge: (json['badge'] ?? '').toString(),
      enabled: json['enabled'] == true,
      requiresAdmin: json['requiresAdmin'] == true,
      isSystem: json['isSystem'] == true,
      isOrphan: json['isOrphan'] == true,
      isCustom: json['isCustom'] == true,
      isAvailable: json['isAvailable'] != false,
      scopeText: (json['scopeText'] ?? '').toString(),
      technicalPath: (json['technicalPath'] ?? '').toString(),
      command: (json['command'] ?? '').toString(),
      clsid: (json['clsid'] ?? '').toString(),
      packageDisplay: (json['packageDisplay'] ?? '').toString(),
      handlerPath: (json['handlerPath'] ?? '').toString(),
      disabledReason: (json['disabledReason'] ?? '').toString(),
      isExternalDisabled: json['isExternalDisabled'] == true,
      vendorText: (json['vendorText'] ?? '').toString(),
      actionHint: (json['actionHint'] ?? '').toString(),
      iconLetter: (json['iconLetter'] ?? '').toString(),
      types: stringList(json['types']),
      details: (json['details'] is List)
          ? (json['details'] as List)
              .whereType<Map>()
              .map((item) => DetailRow.fromJson(
                    item.map((key, value) => MapEntry(key.toString(), value)),
                  ))
              .toList(growable: false)
          : const <DetailRow>[],
    );
  }

  bool get isModern => kinds.contains('Modern');
  bool get isClassic => kinds.contains('Classic');
  bool get isShellExtension => kinds.contains('ShellExtension');
  bool get isNewMenu => kinds.contains('NewMenu');
  bool get isSendTo => kinds.contains('SendTo');

  bool get hasFileScope => types.any(
        (type) =>
            type == '*' ||
            type == 'AllFilesystemObjects' ||
            type.startsWith('.') ||
            type.contains('SystemFileAssociations'),
      );

  bool get hasFolderScope => types.any(
        (type) =>
            type == 'Directory' ||
            type == 'Folder' ||
            type == 'AllFilesystemObjects' ||
            type == 'LibraryFolder' ||
            type == 'Directory\\Background',
      );

  bool get hasBackgroundScope =>
      types.any((type) => type == 'Directory\\Background');

  bool get hasDriveScope => types.any((type) => type == 'Drive');

  bool get hasDesktopScope => types.any((type) => type == 'DesktopBackground');

  bool matchesSection(NavSection section) {
    switch (section) {
      case NavSection.dashboard:
      case NavSection.settings:
      case NavSection.about:
        return false;
      case NavSection.all:
        return true;
      case NavSection.disabled:
        return !enabled;
      case NavSection.modern:
        return isModern;
      case NavSection.classic:
        return isClassic;
      case NavSection.shellExtensions:
        return isShellExtension;
      case NavSection.newMenu:
        return isNewMenu;
      case NavSection.sendTo:
        return isSendTo;
      case NavSection.custom:
        return isCustom;
      case NavSection.files:
        return hasFileScope;
      case NavSection.folders:
        return hasFolderScope && !hasBackgroundScope;
      case NavSection.background:
        return hasBackgroundScope;
      case NavSection.drives:
        return hasDriveScope;
      case NavSection.desktop:
        return hasDesktopScope;
      case NavSection.fileTypes:
        return false;
    }
  }

  int get sortRank {
    if (isModern) return 0;
    if (isShellExtension) return 1;
    if (isClassic) return 2;
    if (isNewMenu) return 3;
    if (isSendTo) return 4;
    if (isCustom) return 5;
    return 6;
  }

  String get searchableText =>
      '$title $subtitle $scopeText $technicalPath $command $clsid $packageDisplay $vendorText'
          .toLowerCase();

  String get kindLabel {
    if (isModern) return 'Win11 现代';
    if (isShellExtension) return 'Shell 扩展';
    if (isClassic) return '经典菜单';
    if (isNewMenu) return '新建';
    if (isSendTo) return '发送到';
    if (isCustom) return '自定义';
    if (isOrphan) return '孤立项';
    return badge.isEmpty ? '菜单项' : badge;
  }
}

class FileTypeOption {
  const FileTypeOption({
    required this.key,
    required this.display,
    required this.description,
  });

  final String key;
  final String display;
  final String description;

  factory FileTypeOption.fromJson(Map<String, dynamic> json) {
    return FileTypeOption(
      key: (json['key'] ?? '*').toString(),
      display: (json['display'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }
}

class HistoryItem {
  const HistoryItem({
    required this.description,
    required this.time,
    required this.status,
    required this.undone,
  });

  final String description;
  final String time;
  final String status;
  final bool undone;

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      description: (json['description'] ?? '').toString(),
      time: (json['time'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      undone: json['undone'] == true,
    );
  }
}

class ScanData {
  const ScanData({
    required this.entries,
    required this.fileTypes,
    required this.history,
    required this.activeChanges,
    required this.classicMenu,
    required this.elevated,
    required this.dataDir,
    required this.warnings,
  });

  final List<MenuEntry> entries;
  final List<FileTypeOption> fileTypes;
  final List<HistoryItem> history;
  final int activeChanges;
  final bool classicMenu;
  final bool elevated;
  final String dataDir;
  final List<String> warnings;

  factory ScanData.fromJson(Map<String, dynamic> json) {
    List<T> mapList<T>(Object? value, T Function(Map<String, dynamic>) parse) {
      if (value is! List) return <T>[];
      return value
          .whereType<Map>()
          .map((item) => parse(
                item.map((key, value) => MapEntry(key.toString(), value)),
              ))
          .toList(growable: false);
    }

    return ScanData(
      entries: mapList(json['entries'], MenuEntry.fromJson),
      fileTypes: mapList(json['fileTypes'], FileTypeOption.fromJson),
      history: mapList(json['history'], HistoryItem.fromJson),
      activeChanges: (json['activeChanges'] as num?)?.toInt() ?? 0,
      classicMenu: json['classicMenu'] == true,
      elevated: json['elevated'] == true,
      dataDir: (json['dataDir'] ?? '').toString(),
      warnings: json['warnings'] is List
          ? (json['warnings'] as List)
              .map((item) => item.toString())
              .toList(growable: false)
          : const <String>[],
    );
  }

  int get enabledCount => entries.where((entry) => entry.enabled).length;
  int get disabledCount => entries.length - enabledCount;
  int get modernCount => entries.where((entry) => entry.isModern).length;
  int get shellCount => entries.where((entry) => entry.isShellExtension).length;
}
