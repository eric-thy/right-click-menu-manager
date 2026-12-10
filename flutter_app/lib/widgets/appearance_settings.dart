import 'package:flutter/material.dart' hide Text;

import '../app_state.dart';
import '../theme.dart';
import '../translation.dart';
import 'common.dart';
import 'localized_text.dart';
import 'motion.dart';

class AppearanceSettings extends StatelessWidget {
  AppearanceSettings({super.key, required this.state});

  final AppState state;

  static const List<int> _presets = [
    0xFF3F6BF3,
    0xFF7C5CFC,
    0xFF1F9D68,
    0xFFC47A16,
    0xFFD35757,
    0xFF2A9D9A,
    0xFFE05A9B,
  ];

  static const Map<String, String> _fonts = {
    'Microsoft YaHei UI': '微软雅黑 UI',
    'Microsoft YaHei': '微软雅黑',
    'DengXian': '等线',
    'SimSun': '宋体',
    'Segoe UI': 'Segoe UI',
  };

  @override
  Widget build(BuildContext context) {
    final settings = state.settings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel('外观'),
        SurfaceCard(
          padding: EdgeInsets.all(8),
          child: Column(
            children: [
              _line(
                icon: Icons.brightness_6_outlined,
                title: '主题模式',
                subtitle: '跟随系统，或固定浅色 / 深色',
                trailing: _ThemeModeSelector(state: state),
              ),
              Divider(height: 1, indent: 56, endIndent: 12),
              _line(
                icon: Icons.palette_outlined,
                title: '主题色',
                subtitle: '强调色会应用到选中项、开关和按钮',
                trailing: SizedBox.shrink(),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(56, 0, 14, 12),
                child: Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: [
                    for (final value in _presets)
                      _ColorDot(
                        color: Color(value),
                        selected: settings.accentColor == value,
                        onTap: () => state.setAccentColor(value),
                      ),
                    _CustomColorDot(
                      color: Color(settings.accentColor),
                      onTap: () => _pickAccent(context),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, indent: 56, endIndent: 12),
              _line(
                icon: Icons.vertical_split_rounded,
                title: '侧栏',
                subtitle: '收起后只显示图标',
                trailing: Transform.scale(
                  scale: 0.82,
                  child: Switch(
                    value: settings.sidebarCollapsed,
                    onChanged: state.setSidebarCollapsed,
                  ),
                ),
              ),
              Divider(height: 1, indent: 56, endIndent: 12),
              _line(
                icon: Icons.text_fields_rounded,
                title: '字体',
                subtitle: '选择系统中已安装的字体',
                trailing: _Dropdown<String>(
                  value: settings.fontFamily,
                  items: _fonts.entries
                      .map((entry) => DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(entry.value),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) state.setFontFamily(value);
                  },
                ),
              ),
              Divider(height: 1, indent: 56, endIndent: 12),
              _line(
                icon: Icons.format_size_rounded,
                title: '文本缩放',
                subtitle: '${(settings.textScale * 100).round()}%',
                trailing: SizedBox.shrink(),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(50, 0, 10, 4),
                child: Slider(
                  value: settings.textScale,
                  min: 0.85,
                  max: 1.3,
                  divisions: 9,
                  label: '${(settings.textScale * 100).round()}%',
                  onChanged: state.setTextScale,
                ),
              ),
              Divider(height: 1, indent: 56, endIndent: 12),
              _line(
                icon: Icons.translate_rounded,
                title: '语言 / Language',
                subtitle: '切换界面语言，重启后仍会保留',
                trailing: _Dropdown<String>(
                  value: settings.language,
                  items: const [
                    DropdownMenuItem(value: 'system', child: Text('跟随系统')),
                    DropdownMenuItem(value: 'zh', child: Text('简体中文')),
                    DropdownMenuItem(value: 'en', child: Text('English')),
                  ],
                  onChanged: (value) {
                    if (value != null) state.setLanguage(value);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _line({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 11, 12, 10),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.cardMuted,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 16, color: AppColors.textSecondary),
          ),
          SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.4,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          PressableScale(child: trailing),
        ],
      ),
    );
  }

  Future<void> _pickAccent(BuildContext context) async {
    final picked = await showDialog<Color>(
      context: context,
      builder: (context) =>
          _ColorPickerDialog(initial: Color(state.settings.accentColor)),
    );
    if (picked != null) {
      await state.setAccentColor(picked.toARGB32());
    }
  }
}

class _ThemeModeSelector extends StatelessWidget {
  _ThemeModeSelector({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final modes = {
      'system': '跟随系统',
      'light': '浅色',
      'dark': '深色',
    };
    return Container(
      padding: EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.cardMuted,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: modes.entries.map((entry) {
          final selected = state.settings.themeMode == entry.key;
          return GestureDetector(
            onTap: () => state.setThemeMode(entry.key),
            child: AnimatedContainer(
              duration: Motion.normal,
              curve: Motion.smooth,
              padding: EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? AppColors.card : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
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
              child: Text(
                entry.value,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? AppColors.text : AppColors.textSecondary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _Dropdown<T> extends StatelessWidget {
  _Dropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      constraints: BoxConstraints(maxWidth: 134),
      padding: EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: AppColors.cardMuted,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: Icon(Icons.expand_more_rounded, size: 15),
          style: TextStyle(fontSize: 10.5, color: AppColors.text),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: _hex(color),
      child: PressableScale(
        pressedScale: 0.9,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: Motion.normal,
            width: 25,
            height: 25,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? AppColors.text : Colors.transparent,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x18000000),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: selected
                ? Icon(Icons.check_rounded, size: 14, color: Colors.white)
                : null,
          ),
        ),
      ),
    );
  }

  String _hex(Color color) {
    final value = color.toARGB32() & 0xFFFFFF;
    return '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}

class _CustomColorDot extends StatelessWidget {
  _CustomColorDot({required this.color, required this.onTap});

  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: translateForLocale(
        '自定义取色',
        Localizations.localeOf(context).languageCode,
      ),
      child: PressableScale(
        pressedScale: 0.9,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 25,
            height: 25,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: [
                  Colors.red,
                  Colors.orange,
                  Colors.yellow,
                  Colors.green,
                  Colors.cyan,
                  Colors.blue,
                  Colors.purple,
                  Colors.red,
                ],
              ),
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: Center(
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorPickerDialog extends StatefulWidget {
  _ColorPickerDialog({required this.initial});

  final Color initial;

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late HSVColor _hsv;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.initial);
  }

  @override
  Widget build(BuildContext context) {
    final color = _hsv.toColor();
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 360,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '自定义主题色',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                Spacer(),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            _slider(
              label: '色相',
              value: _hsv.hue,
              min: 0,
              max: 360,
              activeColor: color,
              onChanged: (value) =>
                  setState(() => _hsv = _hsv.withHue(value)),
            ),
            _slider(
              label: '饱和度',
              value: _hsv.saturation,
              min: 0,
              max: 1,
              activeColor: color,
              onChanged: (value) =>
                  setState(() => _hsv = _hsv.withSaturation(value)),
            ),
            _slider(
              label: '明度',
              value: _hsv.value,
              min: 0,
              max: 1,
              activeColor: color,
              onChanged: (value) =>
                  setState(() => _hsv = _hsv.withValue(value)),
            ),
            SizedBox(height: 10),
            Text(
              _hex(color),
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textTertiary,
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                PressableScale(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('取消'),
                  ),
                ),
                SizedBox(width: 6),
                PressableScale(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, color),
                    child: Text('应用'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _slider({
    required String label,
    required double value,
    required double min,
    required double max,
    required Color activeColor,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          activeColor: activeColor,
          onChanged: onChanged,
        ),
      ],
    );
  }

  String _hex(Color color) {
    final value = color.toARGB32() & 0xFFFFFF;
    return '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}
