import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/app/router/app_routes.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/presentation/widgets/empty_transactions.dart';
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
          children: [
            Expanded(
              child: Text(
                l10n.homeRecentTransactionsTitle,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.transactions),
              child: Text(l10n.homeSeeAllButton),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: transactions.isEmpty
                ? const EmptyTransactions()
                : Column(
                    children: [
                      for (final (index, transaction)
                          in transactions.indexed) ...[
                        if (index > 0) const Divider(),
                        TransactionTile(transaction: transaction),
                      ],
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
