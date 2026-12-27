import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class const CodeInput({
  required final TextEditingController controller,
  required final ValueChanged<String> onChanged,
  final bool enabled = true,
  final bool hasError = false,
  final int length = 6,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => Row(
              children: [
                for (var i = 0; i < length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _Box(
                      digit: i < value.text.length ? value.text[i] : '',
                      active: enabled && i == value.text.length,
                      hasError: hasError,
                      colors: colors,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: controller,
                enabled: enabled,
                autofocus: true,
                showCursor: false,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(length),
                ],
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class const _Box({
  required final String digit,
  required final bool active,
  required final bool hasError,
  required final ColorScheme colors,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final borderColor = hasError
        ? colors.error
        : active
        ? colors.primary
        : Colors.transparent;
    return AspectRatio(
      aspectRatio: 0.85,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Center(
          child: Text(
            digit,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
