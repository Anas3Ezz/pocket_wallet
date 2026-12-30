import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

class const OtpCountdown({
  required final int expiresIn,
  required final int resendIn,
  required final VoidCallback? onResend,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        _TimerPill(
          text: expiresIn > 0
              ? l10n.otpExpiresIn(_formatSeconds(expiresIn))
              : l10n.otpExpired,
          expired: expiresIn <= 0,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: onResend,
          child: Text(
            resendIn > 0 ? l10n.otpResendIn(resendIn) : l10n.otpResendButton,
          ),
        ),
      ],
    );
  }
}

class const _TimerPill({
  required final String text,
  required final bool expired,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = expired
        ? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.schedule_rounded, size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatSeconds(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
