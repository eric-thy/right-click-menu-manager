import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'models.dart';

class BackendException implements Exception {
  BackendException(this.message);

  final String message;

  @override
  String toString() => message;
}

class BackendResult {
  BackendResult({
    required this.ok,
    required this.message,
    required this.data,
  });

  final bool ok;
  final String message;
  final Map<String, dynamic>? data;

  List<MenuEntry> get entries {
    final value = data?['entries'];
    if (value is! List) return <MenuEntry>[];
    return value
        .whereType<Map>()
        .map((item) => MenuEntry.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ))
        .toList(growable: false);
  }

  ScanData? get scan {
    final value = data;
    if (value == null) return null;
    if (!value.containsKey('entries') || !value.containsKey('history')) {
      return null;
    }
    return ScanData.fromJson(value);
  }
}

class FileTypeResult {
  FileTypeResult({
    required this.ok,
    required this.message,
    required this.entries,
    required this.scan,
  });

  final bool ok;
  final String message;
  final List<MenuEntry> entries;
  final ScanData? scan;
}

class BackendService {
  static final BackendService instance = BackendService._();

  BackendService._();

  // The installer and CMake deploy the bridge beside the runner. Never
  // extract or start another copy from a user-writable fallback directory.
  Future<BackendResult> _invoke(
    String command, {
    Map<String, String> options = const <String, String>{},
  }) async {
    final dir = File(Platform.resolvedExecutable).parent;
    final helperPath = '${dir.path}${Platform.pathSeparator}cmm_helper.exe';
    if (!await File(helperPath).exists()) {
      throw BackendException('找不到扫描组件，请重新安装右键菜单管理器。');
    }
    final output = File(
      '${dir.path}${Platform.pathSeparator}response_'
      '${DateTime.now().microsecondsSinceEpoch}.json',
    );
    final args = <String>[command];
    options.forEach((key, value) {
      args
        ..add('--$key')
        ..add(value);
    });
    args
      ..add('--output')
      ..add(output.path);

    Process? process;
    try {
      process = await Process.start(helperPath, args, runInShell: false);
      final stderrFuture = process.stderr.transform(utf8.decoder).join();
      var timedOut = false;
      try {
        await process.exitCode.timeout(Duration(seconds: 60));
      } on TimeoutException {
        timedOut = true;
        process.kill();
      }
      final stderrText = await stderrFuture;
      if (timedOut) {
        throw BackendException('扫描组件响应超时');
      }
      if (!await output.exists()) {
        throw BackendException(
          '扫描组件没有返回结果（退出码 ${await process.exitCode}）'
          '${stderrText.trim().isEmpty ? '' : '：${stderrText.trim()}'}',
        );
      }
      final raw = await output.readAsString(encoding: utf8);
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        throw BackendException('扫描组件返回了无效数据');
      }
      final map = decoded.map((key, value) => MapEntry(key.toString(), value));
      final ok = map['ok'] == true;
      final message = (map['message'] ?? '').toString();
      if (!ok && message.isEmpty) {
        throw BackendException('扫描组件执行失败');
      }
      return BackendResult(ok: ok, message: message, data: map);
    } on BackendException {
      rethrow;
    } on ProcessException catch (error) {
      throw BackendException('无法启动扫描组件：${error.message}');
    } finally {
      try {
        if (await output.exists()) await output.delete();
      } catch (_) {}
      process?.stdin.close();
    }
  }

  Future<ScanData> scan() async {
    final result = await _invoke('scan');
    final scan = result.scan;
    if (!result.ok || scan == null) {
      throw BackendException(result.message.isEmpty ? '扫描右键菜单失败' : result.message);
    }
    return scan;
  }

  Future<BackendResult> toggle(String id, bool enable) {
    return _invoke('toggle', options: {'id': id, 'enable': enable.toString()});
  }

  Future<BackendResult> undo() => _invoke('undo');

  Future<BackendResult> restoreAll() => _invoke('restore');

  Future<BackendResult> setClassicMenu(bool classic) {
    return _invoke('set-menu-style', options: {'classic': classic.toString()});
  }

  Future<BackendResult> restartExplorer() => _invoke('restart-explorer');

  Future<BackendResult> openDataFolder() => _invoke('open-data-folder');

  Future<BackendResult> addCustom({
    required String scope,
    required String label,
    required String command,
    required String icon,
    required bool extended,
  }) {
    return _invoke('add-custom', options: {
      'scope': scope,
      'label': label,
      'command': command,
      'icon': icon,
      'extended': extended.toString(),
    });
  }

  Future<BackendResult> deleteCustom(String id) {
    return _invoke('delete-custom', options: {'id': id});
  }

  Future<FileTypeResult> fileType(String key) async {
    final result = await _invoke('file-type', options: {'key': key});
    return FileTypeResult(
      ok: result.ok,
      message: result.message,
      entries: result.entries,
      scan: result.scan,
    );
  }
}
