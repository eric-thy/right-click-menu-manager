import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/material.dart' hide Text;

import '../theme.dart';
import '../translation.dart';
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
    this.hint = '',
    this.enabled = true,
  });

  final T value;
  final List<AppSelectOption<T>> options;
  final ValueChanged<T> onChanged;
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
    final language = Localizations.localeOf(context).languageCode;
    final style = Theme.of(context).textTheme.bodySmall!
        .copyWith(fontSize: 12, height: 1.3, color: AppColors.text);
    // Reserve space for the longest localized label, even after selecting a
    // shorter option. Dialog fields may supply a wider, tight constraint.
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    double labelWidth = 0;
    for (final option in options) {
      painter.text = TextSpan(
        text: translateForLocale(option.label, language),
        style: style.copyWith(fontWeight: FontWeight.w600),
      );
      painter.layout();
      if (painter.width > labelWidth) labelWidth = painter.width;
    }
    painter.dispose();
    final preferred = (labelWidth.ceilToDouble() + 54).clamp(104.0, 320.0);
    final radius = BorderRadius.circular(12);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.constrainWidth(preferred);
        return MenuAnchor(
          animated: true,
          alignmentOffset: const Offset(0, 5),
          style: MenuStyle(
            side: WidgetStatePropertyAll(
              BorderSide(
                color: AppColors.border.withValues(alpha: .65),
                width: .8,
              ),
            ),
            minimumSize: WidgetStatePropertyAll(Size(width, 0)),
            maximumSize: WidgetStatePropertyAll(Size(width, double.infinity)),
            padding: const WidgetStatePropertyAll(EdgeInsets.all(5)),
            elevation: const WidgetStatePropertyAll(5),
            shadowColor: const WidgetStatePropertyAll(Color(0x44000000)),
            backgroundColor: WidgetStatePropertyAll(AppColors.card),
            surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
          ),
          menuChildren: [for (final option in options) _item(option, style)],
          builder: (context, controller, child) {
            final open = controller.isOpen;
            return PressableScale(
              enabled: enabled,
              pressedScale: .98,
              child: Material(
                color: open ? AppColors.accentSoft : AppColors.cardMuted,
                borderRadius: radius,
                child: InkWell(
                  borderRadius: radius,
                  onTap: !enabled
                      ? null
                      : () {
                          if (controller.isOpen) {
                            controller.close();
                          } else {
                            controller.open();
                          }
                        },
                  child: Container(
                    width: width,
                    height: 36,
                    padding: const EdgeInsets.only(left: 12, right: 9),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: style,
                          ),
                        ),
                        const SizedBox(width: 5),
                        AnimatedRotation(
                          duration: Motion.normal,
                          curve: Motion.smooth,
                          turns: open ? .5 : 0,
                          child: Icon(
                            Icons.expand_more_rounded,
                            size: 17,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _item(AppSelectOption<T> option, TextStyle style) {
    final selected = option.value == value;
    return Semantics(
      selected: selected,
      child: MenuItemButton(
        autofocus: selected,
        onPressed: () {
          if (!selected) onChanged(option.value);
        },
        clipBehavior: Clip.antiAlias,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 34)),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 8),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          backgroundColor: WidgetStatePropertyAll(
            selected ? AppColors.accentSoft : Colors.transparent,
          ),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed))
              return AppColors.accent.withValues(alpha: .14);
            if (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused)) {
              return selected
                  ? AppColors.accent.withValues(alpha: .06)
                  : AppColors.cardMuted;
            }
            return null;
          }),
        ),
        trailingIcon: selected
            ? Icon(Icons.check_rounded, size: 16, color: AppColors.accent)
            : null,
        child: Text(
          option.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// A controlled selector. The thumb moves locally during a drag. Only the
/// final choice is sent to settings, so crossing a theme never applies it.
class AppSegmentedSelect<T> extends StatefulWidget {
  const AppSegmentedSelect({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  State<AppSegmentedSelect<T>> createState() => _AppSegmentedSelectState<T>();
}

class _AppSegmentedSelectState<T> extends State<AppSegmentedSelect<T>>
    with SingleTickerProviderStateMixin {
  static const _padding = 3.0;
  late final AnimationController _position;
  double? _grabOffset;

  int get _count => widget.options.length;
  double get _target {
    final index = widget.options.keys.toList().indexOf(widget.value);
    assert(_count >= 2 && index >= 0);
    return index / (_count - 1);
  }

  @override
  void initState() {
    super.initState();
    _position = AnimationController(
      vsync: this,
      value: _target,
      duration: Motion.normal,
    );
  }

  @override
  void didUpdateWidget(covariant AppSegmentedSelect<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value || oldWidget.options.length != _count) {
      _settle();
    }
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  void _settle() {
    _grabOffset = null;
    _position.animateTo(_target, curve: Motion.smooth);
  }

  // Work in segment units. A grab near either end of the thumb should
  // preserve its distance from the pointer, even if a tap is still animating.
  double _segmentAt(double x) {
    final width = context.size!.width;
    final dx = Directionality.of(context) == TextDirection.rtl ? width - x : x;
    return (dx - _padding) * _count / (width - 2 * _padding) - .5;
  }

  void _start(DragStartDetails details) {
    _position.stop();
    final offset =
        _segmentAt(details.localPosition.dx) - _position.value * (_count - 1);
    _grabOffset = offset.abs() <= .5 ? offset : 0;
  }

  void _move(DragUpdateDetails details) {
    if (_grabOffset == null) return;
    // AnimationController clamps its value to [0, 1] at the track ends.
    _position.value =
        (_segmentAt(details.localPosition.dx) - _grabOffset!) / (_count - 1);
  }

  void _end(DragEndDetails details) {
    if (_grabOffset == null) return;
    _grabOffset = null;
    final value = widget.options.keys.elementAt(
      (_position.value * (_count - 1)).round(),
    );
    if (value == widget.value) {
      _settle();
    } else {
      widget.onChanged(value);
    }
  }

  void _cancel() {
    if (_grabOffset != null) _settle();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelLarge!
        .copyWith(fontSize: 12, height: 1.25, fontWeight: FontWeight.w600);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final fraction = 1 / _count;
    // An accepted horizontal drag can also end on a pointer cancellation.
    return Listener(
      onPointerCancel: (_) => _cancel(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        dragStartBehavior: DragStartBehavior.down,
        onHorizontalDragStart: _start,
        onHorizontalDragUpdate: _move,
        onHorizontalDragEnd: _end,
        onHorizontalDragCancel: _cancel,
        child: IntrinsicWidth(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.cardMuted,
              borderRadius: radius,
            ),
            child: Padding(
              padding: const EdgeInsets.all(_padding),
              child: AnimatedBuilder(
                animation: _position,
                builder: (context, labels) {
                  final progress = rtl ? 1 - _position.value : _position.value;
                  final left = progress * (1 - fraction);
                  final right = (left + fraction).clamp(0.0, 1.0);
                  final inactive = AppColors.textSecondary;
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment(2 * progress - 1, 0),
                          child: FractionallySizedBox(
                            widthFactor: fraction,
                            heightFactor: 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                borderRadius: radius,
                                boxShadow: [
                                  BoxShadow(
                                    color: scheme.primary.withValues(
                                      alpha: .18,
                                    ),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Change the ink color exactly where the thumb crosses a label.
                      ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (rect) => LinearGradient(
                          colors: [
                            inactive,
                            scheme.onPrimary,
                            scheme.onPrimary,
                            inactive,
                          ],
                          stops: [left, left, right, right],
                        ).createShader(rect),
                        child: labels!,
                      ),
                    ],
                  );
                },
                child: Row(
                  children: [
                    for (final option in widget.options.entries)
                      Expanded(
                        child: Semantics(
                          selected: widget.value == option.key,
                          inMutuallyExclusiveGroup: true,
                          button: true,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: radius,
                              splashFactory: NoSplash.splashFactory,
                              highlightColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                              onTap: () {
                                if (widget.value != option.key)
                                  widget.onChanged(option.key);
                              },
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minWidth: 68,
                                  minHeight: 30,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  child: Center(
                                    child: Text(
                                      option.value,
                                      style: style,
                                      maxLines: 1,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
