import 'dart:convert';
import 'dart:io';

class AppSettings {
  AppSettings({
    this.autoCheckUpdates = true,
    this.updateChannel = 'stable',
    this.themeMode = 'system',
    this.accentColor = 0xFF3F6BF3,
    this.fontFamily = 'Microsoft YaHei UI',
    this.textScale = 1.0,
    this.language = 'system',
    this.sidebarCollapsed = false,
  });

  final bool autoCheckUpdates;
  final String updateChannel;
  final String themeMode;
  final int accentColor;
  final String fontFamily;
  final double textScale;
  final String language;
  final bool sidebarCollapsed;

  AppSettings copyWith({
    bool? autoCheckUpdates,
    String? updateChannel,
    String? themeMode,
    int? accentColor,
    String? fontFamily,
    double? textScale,
    String? language,
    bool? sidebarCollapsed,
  }) {
    return AppSettings(
      autoCheckUpdates: autoCheckUpdates ?? this.autoCheckUpdates,
      updateChannel: updateChannel ?? this.updateChannel,
      themeMode: themeMode ?? this.themeMode,
      accentColor: accentColor ?? this.accentColor,
      fontFamily: fontFamily ?? this.fontFamily,
      textScale: textScale ?? this.textScale,
      language: language ?? this.language,
      sidebarCollapsed: sidebarCollapsed ?? this.sidebarCollapsed,
    );
  }

  Map<String, dynamic> toJson() => {
        'autoCheckUpdates': autoCheckUpdates,
        'updateChannel': updateChannel,
        'themeMode': themeMode,
        'accentColor': accentColor,
        'fontFamily': fontFamily,
        'textScale': textScale,
        'language': language,
        'sidebarCollapsed': sidebarCollapsed,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final channel = (json['updateChannel'] ?? 'stable').toString();
    final mode = (json['themeMode'] ?? 'system').toString();
    final language = (json['language'] ?? 'system').toString();
    final scale = (json['textScale'] as num?)?.toDouble() ?? 1.0;
    return AppSettings(
      autoCheckUpdates: json['autoCheckUpdates'] != false,
      updateChannel: channel == 'preview' ? 'preview' : 'stable',
      themeMode: ['light', 'dark', 'system'].contains(mode) ? mode : 'system',
      accentColor: (json['accentColor'] as num?)?.toInt() ?? 0xFF3F6BF3,
      fontFamily: (json['fontFamily'] ?? 'Microsoft YaHei UI').toString(),
      textScale: scale.clamp(0.85, 1.3),
      language: ['system', 'zh', 'en'].contains(language) ? language : 'system',
      sidebarCollapsed: json['sidebarCollapsed'] == true,
    );
  }

  static String get _path {
    final local = Platform.environment['LOCALAPPDATA'];
    final base = (local == null || local.isEmpty)
        ? Directory.systemTemp.path
        : local;
    return '$base${Platform.pathSeparator}RightClickMenuManagerData'
        '${Platform.pathSeparator}settings.json';
  }

  static Future<AppSettings> load() async {
    try {
      final file = File(_path);
      if (!await file.exists()) return AppSettings();
      final decoded = jsonDecode(await file.readAsString(encoding: utf8));
      if (decoded is Map) {
        return AppSettings.fromJson(
          decoded.map((key, value) => MapEntry(key.toString(), value)),
        );
      }
    } catch (_) {}
    return AppSettings();
  }

  Future<void> save() async {
    try {
      final file = File(_path);
      await file.parent.create(recursive: true);
      await file.writeAsString(
        JsonEncoder.withIndent('  ').convert(toJson()),
        encoding: utf8,
        flush: true,
      );
    } catch (_) {}
  }
}
