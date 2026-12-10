import 'package:flutter/material.dart' hide Text;

import '../models.dart';
import '../theme.dart';
import '../translation.dart';
import 'localized_text.dart';
import 'motion.dart';

class FileTypeSelect extends StatelessWidget {
  FileTypeSelect({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.width = 218,
    this.enabled = true,
  });

  final List<FileTypeOption> options;
  final String value;
  final ValueChanged<String> onChanged;
  final double width;
  final bool enabled;

  String get _label {
    for (final option in options) {
      if (option.key == value) return option.display;
    }
    return '选择文件类型';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 36,
      child: PressableScale(
        enabled: enabled,
        child: Material(
          color: AppColors.cardMuted,
          borderRadius: BorderRadius.circular(9),
          child: InkWell(
            onTap: enabled ? () => _open(context) : null,
            borderRadius: BorderRadius.circular(9),
            hoverColor: AppColors.card,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  SizedBox(width: 5),
                  Icon(
                    Icons.expand_more_rounded,
                    size: 15,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => _FileTypeDialog(
        options: options,
        selected: value,
      ),
    );
    if (selected != null && selected != value) onChanged(selected);
  }
}

class _FileTypeDialog extends StatefulWidget {
  _FileTypeDialog({required this.options, required this.selected});

  final List<FileTypeOption> options;
  final String selected;

  @override
  State<_FileTypeDialog> createState() => _FileTypeDialogState();
}

class _FileTypeDialogState extends State<_FileTypeDialog> {
  late final TextEditingController _search;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _search = TextEditingController();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<FileTypeOption> get _filtered {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return widget.options;
    return widget.options
        .where(
          (option) =>
              option.display.toLowerCase().contains(query) ||
              option.key.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 460,
        constraints: BoxConstraints(maxHeight: 560),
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
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(18, 16, 10, 10),
              child: Row(
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 19,
                    color: AppColors.accent,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '选择文件类型',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  Text(
                    '${filtered.length}',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  SizedBox(width: 6),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, size: 18),
                    color: AppColors.textTertiary,
                    splashRadius: 18,
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18, 0, 18, 10),
              child: TextField(
                controller: _search,
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                style: TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  hintText: translateForLocale(
                    '搜索文件类型',
                    Localizations.localeOf(context).languageCode,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 17,
                    color: AppColors.textTertiary,
                  ),
                  prefixIconConstraints: BoxConstraints(minWidth: 36),
                ),
              ),
            ),
            Divider(height: 1),
            Flexible(
              child: filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: Text(
                          '没有匹配的文件类型',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.fromLTRB(8, 4, 8, 8),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final option = filtered[index];
                        final selected = option.key == widget.selected;
                        return Material(
                          color: selected
                              ? AppColors.accentSoft
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                          child: InkWell(
                            onTap: () => Navigator.pop(context, option.key),
                            borderRadius: BorderRadius.circular(9),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 9,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          option.display,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: selected
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                            color: selected
                                                ? AppColors.accent
                                                : AppColors.text,
                                          ),
                                        ),
                                        if (option.description.isNotEmpty) ...[
                                          SizedBox(height: 2),
                                          Text(
                                            option.description,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              color: AppColors.textTertiary,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (selected)
                                    Icon(
                                      Icons.check_rounded,
                                      size: 17,
                                      color: AppColors.accent,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
