import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'backend.dart';
import 'constants.dart';
import 'models.dart';
import 'settings.dart';
import 'update_service.dart';

enum ToggleOutcome { success, needsAdmin, failed, busy }

class AppState extends ChangeNotifier {
  final BackendService backend = BackendService.instance;

  ScanData? scan;
  List<MenuEntry> fileTypeEntries = <MenuEntry>[];
  AppSettings settings = AppSettings();
  UpdateInfo? availableUpdate;

  NavSection section = NavSection.dashboard;
  String search = '';
  EntryFilter filter = EntryFilter.all;
  String selectedFileType = '*';

  bool isLoading = true;
  bool refreshing = false;
  bool fileTypeLoading = false;
  bool checkingUpdate = false;
  bool busyGlobal = false;
  String? fatalError;

  final Set<String> busyIds = <String>{};

  String? toastMessage;
  bool toastError = false;
  int toastSerial = 0;

  bool _started = false;

  Future<void> initialize() async {
    if (_started) return;
    _started = true;
    settings = await AppSettings.load();
    try {
      scan = await backend.scan();
    } catch (error) {
      fatalError = error.toString();
    }
    isLoading = false;
    notifyListeners();
    if (scan != null && settings.autoCheckUpdates) {
      unawaited(checkUpdates(silent: true));
    }
  }

  Future<void> refresh() async {
    if (refreshing) return;
    refreshing = true;
    notifyListeners();
    try {
      scan = await backend.scan();
      fatalError = null;
      if (section == NavSection.fileTypes) {
        await _reloadFileType(notify: false);
      }
    } catch (error) {
      fatalError = error.toString();
      _toast('刷新失败：$error', error: true);
    } finally {
      refreshing = false;
      notifyListeners();
    }
  }

  void selectSection(NavSection value) {
    section = value;
    if (value == NavSection.fileTypes &&
        fileTypeEntries.isEmpty &&
        !fileTypeLoading) {
      unawaited(loadFileType(selectedFileType));
    }
    notifyListeners();
  }

  void setSearch(String value) {
    if (search == value) return;
    search = value;
    notifyListeners();
  }

  void setFilter(EntryFilter value) {
    if (filter == value) return;
    filter = value;
    notifyListeners();
  }

  List<MenuEntry> get allEntries => scan?.entries ?? <MenuEntry>[];

  List<FileTypeOption> get fileTypes => scan?.fileTypes ?? <FileTypeOption>[];

  List<MenuEntry> get baseEntries {
    if (section == NavSection.fileTypes) return fileTypeEntries;
    return allEntries.where((entry) => entry.matchesSection(section)).toList();
  }

  List<MenuEntry> get visibleEntries {
    var entries = baseEntries;
    if (filter == EntryFilter.enabled) {
      entries = entries.where((entry) => entry.enabled).toList();
    } else if (filter == EntryFilter.disabled) {
      entries = entries.where((entry) => !entry.enabled).toList();
    }
    final query = search.trim().toLowerCase();
    if (query.isNotEmpty) {
      entries = entries
          .where((entry) => entry.searchableText.contains(query))
          .toList();
    }
    entries = List<MenuEntry>.of(entries)
      ..sort((a, b) {
        if (a.enabled != b.enabled) return a.enabled ? -1 : 1;
        final rank = a.sortRank.compareTo(b.sortRank);
        if (rank != 0) return rank;
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      });
    return entries;
  }

  int countFor(NavSection value) {
    if (value == NavSection.fileTypes) return fileTypes.length;
    if (value == NavSection.all) return allEntries.length;
    if (value == NavSection.disabled) {
      return allEntries.where((entry) => !entry.enabled).length;
    }
    return allEntries.where((entry) => entry.matchesSection(value)).length;
  }

  int get enabledCount => allEntries.where((entry) => entry.enabled).length;
  int get disabledCount => allEntries.length - enabledCount;
  int get modernCount => allEntries.where((entry) => entry.isModern).length;
  int get shellCount => allEntries.where((entry) => entry.isShellExtension).length;

  bool get elevated => scan?.elevated == true;

  List<HistoryItem> get history => scan?.history ?? <HistoryItem>[];

  String get dataDir => scan?.dataDir ?? '';

  bool get hasFiltering => search.trim().isNotEmpty || filter != EntryFilter.all;

  Future<ToggleOutcome> toggle(MenuEntry entry) async {
    if (busyIds.contains(entry.id)) return ToggleOutcome.busy;
    if (entry.requiresAdmin && !elevated) return ToggleOutcome.needsAdmin;
    busyIds.add(entry.id);
    notifyListeners();
    try {
      final targetId = _resolveToggleId(entry);
      final result = await backend.toggle(targetId, !entry.enabled);
      if (!result.ok) {
        _toast(result.message.isEmpty ? '切换失败' : result.message, error: true);
        return ToggleOutcome.failed;
      }
      final updated = result.scan;
      if (updated != null) {
        scan = updated;
        if (section == NavSection.fileTypes) {
          await _reloadFileType(notify: false);
        } else {
          _syncFileTypeEntries(updated);
        }
      }
      _toast(!entry.enabled ? '已启用「${entry.title}」' : '已禁用「${entry.title}」');
      return ToggleOutcome.success;
    } catch (error) {
      _toast('切换失败：$error', error: true);
      return ToggleOutcome.failed;
    } finally {
      busyIds.remove(entry.id);
      notifyListeners();
    }
  }

  String _resolveToggleId(MenuEntry entry) {
    if (!entry.id.startsWith('filetype:')) return entry.id;
    final candidates = allEntries
        .where((item) => !item.id.startsWith('filetype:'))
        .toList(growable: false);
    MenuEntry? match;
    if (entry.clsid.isNotEmpty) {
      for (final item in candidates) {
        if (item.clsid.isNotEmpty && item.clsid == entry.clsid) {
          match = item;
          break;
        }
      }
    }
    if (match == null && entry.technicalPath.isNotEmpty) {
      for (final item in candidates) {
        if (item.technicalPath == entry.technicalPath) {
          match = item;
          break;
        }
      }
    }
    if (match == null && entry.command.isNotEmpty) {
      for (final item in candidates) {
        if (item.command == entry.command && item.title == entry.title) {
          match = item;
          break;
        }
      }
    }
    return match?.id ?? entry.id;
  }

  void _syncFileTypeEntries(ScanData updated) {
    if (fileTypeEntries.isEmpty) return;
    final byId = <String, MenuEntry>{
      for (final entry in updated.entries) entry.id: entry,
    };
    fileTypeEntries = fileTypeEntries
        .map((entry) => byId[entry.id] ?? entry)
        .toList(growable: false);
  }

  Future<bool> undo() => _runHistoryAction(backend.undo, '已撤销最后一次修改');

  Future<bool> restoreAll() =>
      _runHistoryAction(backend.restoreAll, '已恢复本工具记录的全部修改');

  Future<bool> _runHistoryAction(
    Future<BackendResult> Function() action,
    String successMessage,
  ) async {
    if (busyGlobal) return false;
    busyGlobal = true;
    notifyListeners();
    try {
      final result = await action();
      if (!result.ok) {
        _toast(result.message.isEmpty ? '操作失败' : result.message, error: true);
        return false;
      }
      final updated = result.scan;
      if (updated != null) scan = updated;
      if (section == NavSection.fileTypes) {
        await _reloadFileType(notify: false);
      }
      _toast(result.message.isEmpty ? successMessage : result.message);
      return true;
    } catch (error) {
      _toast('操作失败：$error', error: true);
      return false;
    } finally {
      busyGlobal = false;
      notifyListeners();
    }
  }

  Future<void> restartExplorer() async {
    if (busyGlobal) return;
    busyGlobal = true;
    notifyListeners();
    try {
      final result = await backend.restartExplorer();
      if (!result.ok) {
        _toast(result.message.isEmpty ? '重启资源管理器失败' : result.message, error: true);
      } else {
        _toast('资源管理器已重启');
      }
    } catch (error) {
      _toast('重启资源管理器失败：$error', error: true);
    } finally {
      busyGlobal = false;
      notifyListeners();
    }
  }

  Future<bool> setClassicMenu(bool classic) async {
    if (busyGlobal) return false;
    busyGlobal = true;
    notifyListeners();
    try {
      final result = await backend.setClassicMenu(classic);
      if (!result.ok) {
        _toast(result.message.isEmpty ? '切换菜单样式失败' : result.message, error: true);
        return false;
      }
      final updated = result.scan;
      if (updated != null) scan = updated;
      if (section == NavSection.fileTypes) {
        await _reloadFileType(notify: false);
      }
      _toast(classic ? '已切换为经典右键菜单' : '已切换为 Win11 现代右键菜单');
      return true;
    } catch (error) {
      _toast('切换菜单样式失败：$error', error: true);
      return false;
    } finally {
      busyGlobal = false;
      notifyListeners();
    }
  }

  Future<void> loadFileType(String key) async {
    selectedFileType = key;
    fileTypeLoading = true;
    notifyListeners();
    try {
      final result = await backend.fileType(key);
      if (!result.ok) {
        _toast(result.message.isEmpty ? '读取文件类型失败' : result.message, error: true);
        fileTypeEntries = <MenuEntry>[];
      } else {
        fileTypeEntries = result.entries;
      }
    } catch (error) {
      _toast('读取文件类型失败：$error', error: true);
      fileTypeEntries = <MenuEntry>[];
    } finally {
      fileTypeLoading = false;
      notifyListeners();
    }
  }

  Future<void> _reloadFileType({bool notify = true}) async {
    try {
      final result = await backend.fileType(selectedFileType);
      if (result.ok) fileTypeEntries = result.entries;
    } catch (_) {}
    if (notify) notifyListeners();
  }

  Future<bool> addCustom({
    required String scope,
    required String label,
    required String command,
    required String icon,
    required bool extended,
  }) async {
    if (busyGlobal) return false;
    busyGlobal = true;
    notifyListeners();
    try {
      final result = await backend.addCustom(
        scope: scope,
        label: label,
        command: command,
        icon: icon,
        extended: extended,
      );
      if (!result.ok) {
        _toast(result.message.isEmpty ? '创建失败' : result.message, error: true);
        return false;
      }
      final updated = result.scan;
      if (updated != null) scan = updated;
      _toast('自定义菜单项已创建');
      return true;
    } catch (error) {
      _toast('创建失败：$error', error: true);
      return false;
    } finally {
      busyGlobal = false;
      notifyListeners();
    }
  }

  Future<bool> deleteCustom(MenuEntry entry) async {
    if (busyGlobal) return false;
    busyGlobal = true;
    notifyListeners();
    try {
      final result = await backend.deleteCustom(entry.id);
      if (!result.ok) {
        _toast(result.message.isEmpty ? '删除失败' : result.message, error: true);
        return false;
      }
      final updated = result.scan;
      if (updated != null) scan = updated;
      fileTypeEntries = fileTypeEntries
          .where((item) => item.id != entry.id)
          .toList(growable: false);
      _toast('已删除「${entry.title}」');
      return true;
    } catch (error) {
      _toast('删除失败：$error', error: true);
      return false;
    } finally {
      busyGlobal = false;
      notifyListeners();
    }
  }

  Future<bool> openDataFolder() async {
    try {
      final result = await backend.openDataFolder();
      if (!result.ok) {
        _toast(result.message.isEmpty ? '打开数据目录失败' : result.message, error: true);
        return false;
      }
      return true;
    } catch (error) {
      _toast('打开数据目录失败：$error', error: true);
      return false;
    }
  }

  Future<bool> elevate() async {
    try {
      final path = Platform.resolvedExecutable.replaceAll("'", "''");
      final result = await Process.run(
        'powershell.exe',
        [
          '-NoProfile',
          '-ExecutionPolicy',
          'Bypass',
          '-Command',
          "Start-Process -FilePath '$path' -Verb RunAs",
        ],
        runInShell: false,
      );
      if (result.exitCode != 0) {
        _toast('取消或无法获取管理员权限', error: true);
        return false;
      }
      _toast('正在以管理员身份重新启动…');
      Future<void>.delayed(Duration(milliseconds: 900), () => exit(0));
      return true;
    } catch (error) {
      _toast('无法获取管理员权限：$error', error: true);
      return false;
    }
  }

  Future<void> checkUpdates({bool silent = false}) async {
    if (checkingUpdate) return;
    checkingUpdate = true;
    notifyListeners();
    final channel = settings.updateChannel;
    try {
      final info = await UpdateService.instance.fetchLatest(channel: channel);
      if (channel != settings.updateChannel) return;
      if (info == null) {
        availableUpdate = null;
        if (!silent) _toast('没有找到可用的发布版本');
        return;
      }
      final newer = UpdateService.instance.isNewer(info.tag, appVersion);
      availableUpdate = newer ? info : null;
      if (!silent) {
        _toast(
          newer
              ? '发现新版本 ${info.tag}'
              : '当前已是最新版本（v$appVersion）',
        );
      }
    } catch (error) {
      if (!silent && channel == settings.updateChannel) {
        _toast('检查更新失败：$error', error: true);
      }
    } finally {
      checkingUpdate = false;
      notifyListeners();
    }
  }

  Future<void> _applySettings(AppSettings value) async {
    settings = value;
    notifyListeners();
    await settings.save();
  }

  Future<void> setAutoCheckUpdates(bool value) =>
      _applySettings(settings.copyWith(autoCheckUpdates: value));

  Future<void> setThemeMode(String value) =>
      _applySettings(settings.copyWith(themeMode: value));

  Future<void> setAccentColor(int value) =>
      _applySettings(settings.copyWith(accentColor: value));

  Future<void> setFontFamily(String value) =>
      _applySettings(settings.copyWith(fontFamily: value));

  Future<void> setTextScale(double value) => _applySettings(
        settings.copyWith(textScale: value.clamp(0.85, 1.3)),
      );

  Future<void> setLanguage(String value) =>
      _applySettings(settings.copyWith(language: value));

  Future<void> setSidebarCollapsed(bool value) =>
      _applySettings(settings.copyWith(sidebarCollapsed: value));

  Future<void> setUpdateChannel(String value) async {
    if (value == settings.updateChannel) return;
    availableUpdate = null;
    await _applySettings(settings.copyWith(updateChannel: value));
  }

  Future<void> openExternal(String url) async {
    try {
      await Process.run(
        'rundll32.exe',
        ['url.dll,FileProtocolHandler', url],
        runInShell: false,
      );
    } catch (error) {
      _toast('无法打开链接：$error', error: true);
    }
  }

  void showToast(String message, {bool error = false}) {
    _toast(message, error: error);
  }

  void _toast(String message, {bool error = false}) {
    toastMessage = message;
    toastError = error;
    toastSerial++;
    notifyListeners();
  }
}
