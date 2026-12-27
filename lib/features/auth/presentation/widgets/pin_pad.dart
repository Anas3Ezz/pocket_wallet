import 'package:material_ui/material_ui.dart';

class const PinPad({
  required final String value,
  required final ValueChanged<String> onChanged,
  final bool enabled = true,
  final bool hasError = false,
  final int length = 6,
  super.key,
}) extends StatelessWidget {
  void _add(String digit) {
    if (value.length < length) onChanged(value + digit);
  }

  void _remove() {
    if (value.isNotEmpty) onChanged(value.substring(0, value.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dotColor = hasError ? colors.error : colors.primary;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < value.length ? dotColor : Colors.transparent,
                    border: Border.all(
                      color: i < value.length
                          ? dotColor
                          : colors.onSurfaceVariant.withValues(alpha: 0.4),
                      width: 1.5,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
          ])
            Row(
              children: [
                for (final digit in row)
                  _Key(onTap: enabled ? () => _add(digit) : null, label: digit),
              ],
            ),
          Row(
            children: [
              const Expanded(child: SizedBox()),
              _Key(onTap: enabled ? () => _add('0') : null, label: '0'),
              _Key(
                onTap: enabled ? _remove : null,
                icon: Icons.backspace_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class const _Key({
  required final VoidCallback? onTap,
  final String? label,
  final IconData? icon,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(40),
          child: SizedBox(
            height: 56,
            child: Center(
              child: label != null
                  ? Text(
                      label!,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  : Icon(icon),
            ),
          ),
        ),
      ),
    );
  }
}
