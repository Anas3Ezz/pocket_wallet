import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/features/home/presentation/bloc/transactions_cubit.dart';
import 'package:pocket_wallet/features/home/presentation/widgets/empty_transactions.dart';
import 'package:pocket_wallet/features/home/presentation/widgets/load_error.dart';
import 'package:pocket_wallet/features/home/presentation/widgets/transaction_tile.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

const _loadMoreDistance = 400;

class const TransactionsView({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.transactionsTitle)),
      body: BlocBuilder<TransactionsCubit, TransactionsState>(
        builder: (context, state) => switch (state) {
          TransactionsLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          TransactionsError(:final failure) => LoadError(
            failure: failure,
            onRetry: () => context.read<TransactionsCubit>().load(),
          ),
          TransactionsLoaded(transactions: []) => const Center(
            child: EmptyTransactions(),
          ),
          TransactionsLoaded() => _TransactionList(state: state),
        },
      ),
    );
  }
}

class const _TransactionList({required final TransactionsLoaded state})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final transactions = state.transactions;
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < _loadMoreDistance) {
          unawaited(context.read<TransactionsCubit>().loadMore());
        }
        return false;
      },
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: transactions.length + (state.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const Divider(),
        itemBuilder: (_, index) => index < transactions.length
            ? TransactionTile(transaction: transactions[index])
            : _LoadMoreFooter(failed: state.loadMoreFailed),
      ),
    );
  }
}

class const _LoadMoreFooter({required final bool failed})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: failed
            ? TextButton(
                onPressed: () =>
                    context.read<TransactionsCubit>().retryLoadMore(),
                child: Text(context.l10n.homeRetryButton),
              )
            : const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
      ),
    );
  }
}
