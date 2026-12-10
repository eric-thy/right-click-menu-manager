import 'package:flutter/material.dart' hide Text;

import '../app_state.dart';
import '../theme.dart';
import '../translation.dart';
import 'app_select.dart';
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
                trailing: AppSelect<String>(
                  value: settings.fontFamily,
                  width: 132,
                  menuWidth: 210,
                  options: _fonts.entries
                      .map(
                        (entry) => AppSelectOption(
                          value: entry.key,
                          label: entry.value,
                        ),
                      )
                      .toList(),
                  onChanged: (value) => state.setFontFamily(value),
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
                trailing: AppSelect<String>(
                  value: settings.language,
                  width: 112,
                  menuWidth: 190,
                  options: [
                    AppSelectOption(value: 'system', label: '跟随系统'),
                    AppSelectOption(value: 'zh', label: '简体中文'),
                    AppSelectOption(value: 'en', label: 'English'),
                  ],
                  onChanged: (value) => state.setLanguage(value),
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
      padding: EdgeInsets.fromLTRB(14, 11, 12, 11),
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
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: modes.entries.map((entry) {
          final selected = state.settings.themeMode == entry.key;
          return Padding(
            padding: EdgeInsets.only(right: 2),
            child: PressableScale(
              pressedScale: 0.96,
              child: GestureDetector(
                onTap: () => state.setThemeMode(entry.key),
                child: AnimatedContainer(
                  duration: Motion.normal,
                  curve: Motion.smooth,
                  padding:
                      EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.card : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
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
                  child: AnimatedDefaultTextStyle(
                    duration: Motion.normal,
                    curve: Motion.smooth,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.w400,
                      color:
                          selected ? AppColors.text : AppColors.textSecondary,
                    ),
                    child: Text(entry.value),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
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

  static const List<int> _swatches = [
    0xFF3F6BF3,
    0xFF7C5CFC,
    0xFF1F9D68,
    0xFFC47A16,
    0xFFD35757,
    0xFF2A9D9A,
    0xFFE05A9B,
    0xFFD4B106,
    0xFF8D6E63,
    0xFF5F6B7A,
  ];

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
        width: 380,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
          boxShadow: [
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
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Text(
              '拖动色板选择颜色',
              style: TextStyle(
                fontSize: 10.5,
                color: AppColors.textTertiary,
              ),
            ),
            SizedBox(height: 14),
            SizedBox(
              height: 180,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final height = constraints.maxHeight;
                  final base = HSVColor.fromAHSV(
                    1,
                    _hsv.hue,
                    1,
                    1,
                  ).toColor();
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanDown: (details) =>
                        _setSaturationValue(details.localPosition, width, height),
                    onPanUpdate: (details) =>
                        _setSaturationValue(details.localPosition, width, height),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Stack(
                        children: [
                          Positioned.fill(child: ColoredBox(color: base)),
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.white, Colors.transparent],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.transparent, Colors.black],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: (_hsv.saturation * width - 8)
                                .clamp(0.0, width - 16),
                            top: ((1 - _hsv.value) * height - 8)
                                .clamp(0.0, height - 16),
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: color,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black45,
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 14),
            SizedBox(
              height: 18,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanDown: (details) =>
                        _setHue(details.localPosition.dx, width),
                    onPanUpdate: (details) =>
                        _setHue(details.localPosition.dx, width),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.red,
                                    Colors.yellow,
                                    Colors.green,
                                    Colors.cyan,
                                    Colors.blue,
                                    Colors.purple,
                                    Colors.red,
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: (_hsv.hue / 360 * (width - 14))
                                .clamp(0.0, width - 14),
                            top: 2,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: color,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black38,
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 14),
            Row(
              children: [
                Text(
                  _hex(color),
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final value in _swatches)
                  GestureDetector(
                    onTap: () => setState(() {
                      _hsv = HSVColor.fromColor(Color(value));
                    }),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Color(value),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _hsv.toColor().toARGB32() == value
                              ? AppColors.text
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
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

  void _setSaturationValue(Offset local, double width, double height) {
    final saturation = (local.dx / width).clamp(0.0, 1.0);
    final value = (1 - local.dy / height).clamp(0.0, 1.0);
    setState(() {
      _hsv = _hsv.withSaturation(saturation).withValue(value);
    });
  }

  void _setHue(double dx, double width) {
    final hue = (dx / width * 360).clamp(0.0, 359.999);
    setState(() {
      _hsv = _hsv.withHue(hue);
    });
  }

  String _hex(Color color) {
    final value = color.toARGB32() & 0xFFFFFF;
    return '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}
