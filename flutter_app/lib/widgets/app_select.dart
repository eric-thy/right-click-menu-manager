import 'package:flutter/material.dart' hide Text;

import '../theme.dart';
import 'localized_text.dart';
import 'motion.dart';

class AppSelectOption<T> {
  AppSelectOption({required this.value, required this.label});

  final T value;
  final String label;
}

class AppSelect<T> extends StatelessWidget {
  AppSelect({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.width,
    this.menuWidth = 220,
    this.plain = false,
    this.hint = '',
    this.enabled = true,
  });

  final T value;
  final List<AppSelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final double? width;
  final double menuWidth;
  final bool plain;
  final String hint;
  final bool enabled;

  String get _label {
    for (final option in options) {
      if (option.value == value) return option.label;
    }
    return hint;
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      enabled: enabled,
      tooltip: '',
      position: PopupMenuPosition.under,
      offset: Offset(0, 7),
      color: AppColors.card,
      surfaceTintColor: Colors.transparent,
      elevation: 12,
      shadowColor: Color(0x33000000),
      padding: EdgeInsets.all(6),
      constraints: BoxConstraints(minWidth: menuWidth, maxWidth: menuWidth + 40),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(color: AppColors.border),
      ),
      itemBuilder: (context) => options
          .map(
            (option) => PopupMenuItem<T>(
              value: option.value,
              height: 44,
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      option.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: option.value == value
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: option.value == value
                            ? AppColors.accent
                            : AppColors.text,
                      ),
                    ),
                  ),
                  if (option.value == value)
                    Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: AppColors.accent,
                    ),
                ],
              ),
            ),
          )
          .toList(),
      onSelected: onChanged,
      child: PressableScale(
        pressedScale: 0.97,
        child: Container(
          height: plain ? 32 : 36,
          width: width,
          padding: EdgeInsets.symmetric(horizontal: plain ? 0 : 10),
          decoration: plain
              ? null
              : BoxDecoration(
                  color: AppColors.cardMuted,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: AppColors.border),
                ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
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
    );
  }
}
