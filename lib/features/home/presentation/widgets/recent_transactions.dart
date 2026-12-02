import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/presentation/widgets/transaction_tile.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

class const RecentTransactions({
  required final List<Transaction> transactions,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.homeRecentTransactionsTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            TextButton(onPressed: null, child: Text(l10n.homeSeeAllButton)),
          ],
        ),
        if (transactions.isEmpty)
          const _EmptyTransactions()
        else
          for (final transaction in transactions) ...[
            TransactionTile(transaction: transaction),
            const Divider(height: 1),
          ],
      ],
    );
  }
}

class const _EmptyTransactions() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(l10n.homeEmptyTitle, style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(l10n.homeEmptySubtitle, style: textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
