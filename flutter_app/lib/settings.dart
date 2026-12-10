import 'dart:convert';
import 'dart:io';

class AppSettings {
  const AppSettings({
    this.autoCheckUpdates = true,
    this.updateChannel = 'stable',
  });

  final bool autoCheckUpdates;
  final String updateChannel;

  AppSettings copyWith({bool? autoCheckUpdates, String? updateChannel}) {
    return AppSettings(
      autoCheckUpdates: autoCheckUpdates ?? this.autoCheckUpdates,
      updateChannel: updateChannel ?? this.updateChannel,
    );
  }

  Map<String, dynamic> toJson() => {
        'autoCheckUpdates': autoCheckUpdates,
        'updateChannel': updateChannel,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final channel = (json['updateChannel'] ?? 'stable').toString();
    return AppSettings(
      autoCheckUpdates: json['autoCheckUpdates'] != false,
      updateChannel: channel == 'preview' ? 'preview' : 'stable',
    );
  }

  static String get _path {
    final local = Platform.environment['LOCALAPPDATA'];
    final base = (local == null || local.isEmpty)
        ? Directory.systemTemp.path
        : local;
    return '$base${Platform.pathSeparator}RightClickMenuManagerFlutter'
        '${Platform.pathSeparator}settings.json';
  }

  static Future<AppSettings> load() async {
    try {
      final file = File(_path);
      if (!await file.exists()) return const AppSettings();
      final decoded = jsonDecode(await file.readAsString(encoding: utf8));
      if (decoded is Map) {
        return AppSettings.fromJson(
          decoded.map((key, value) => MapEntry(key.toString(), value)),
        );
      }
    } catch (_) {}
    return const AppSettings();
  }

  Future<void> save() async {
    try {
      final file = File(_path);
      await file.parent.create(recursive: true);
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(toJson()),
        encoding: utf8,
        flush: true,
      );
    } catch (_) {}
  }
}
