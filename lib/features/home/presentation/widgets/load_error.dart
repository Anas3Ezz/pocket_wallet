import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/error/failure_message.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

class const LoadError({
  required final Failure failure,
  required final VoidCallback onRetry,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(failure.message(context.l10n)),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: onRetry,
            child: Text(context.l10n.homeRetryButton),
          ),
        ],
      ),
    );
  }
}
