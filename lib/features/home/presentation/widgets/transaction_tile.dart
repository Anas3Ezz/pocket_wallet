import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/core/money/money_formatter.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_type.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

class const TransactionTile({required final Transaction transaction, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final isMoneyIn = transaction.type == TransactionType.moneyIn;
    final amount = Money(transaction.amount.amount.abs()).format();

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        child: Icon(isMoneyIn ? Icons.arrow_downward : Icons.arrow_upward),
      ),
      title: Text(
        isMoneyIn
            ? l10n.homeTransactionFrom(transaction.counterparty)
            : l10n.homeTransactionTo(transaction.counterparty),
      ),
      subtitle: Text(
        DateFormat('MMM d, HH:mm', locale).format(transaction.createdAt),
      ),
      trailing: Text(
        '${isMoneyIn ? '+' : '-'}$amount',
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
