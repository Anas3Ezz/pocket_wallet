import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/core/money/money_formatter.dart';
import 'package:pocket_wallet/core/theme/app_theme.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_type.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

class const TransactionTile({required final Transaction transaction, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final isMoneyIn = transaction.type == TransactionType.moneyIn;
    final amount = transaction.amount.value.format(
      languageCode: locale.languageCode,
    );
    final accent = isMoneyIn
        ? AppColors.success
        : theme.colorScheme.onSurfaceVariant;

    final date = DateFormat.MMMd(locale.toString()).add_Hm()
      ..useNativeDigits = false;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          isMoneyIn ? Icons.south_west_rounded : Icons.north_east_rounded,
          color: accent,
          size: 20,
        ),
      ),
      title: Text(
        isMoneyIn
            ? l10n.homeTransactionFrom(transaction.counterparty)
            : l10n.homeTransactionTo(transaction.counterparty),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        date.format(transaction.createdAt),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Text(
        '${isMoneyIn ? '+' : '-'}$amount',
        textDirection: TextDirection.ltr,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: isMoneyIn ? AppColors.success : theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}
