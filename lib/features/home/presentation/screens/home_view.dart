import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/core/widgets/load_error.dart';
import 'package:pocket_wallet/features/home/domain/usecases/get_home_data_usecase.dart';
import 'package:pocket_wallet/features/home/presentation/bloc/home_cubit.dart';
import 'package:pocket_wallet/features/home/presentation/widgets/balance_card.dart';
import 'package:pocket_wallet/features/home/presentation/widgets/recent_transactions.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

class const HomeView({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.homeAppBarTitle)),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) => switch (state) {
          HomeLoading() => const Center(child: CircularProgressIndicator()),
          HomeError(:final failure) => LoadError(
            failure: failure,
            onRetry: () => context.read<HomeCubit>().load(),
          ),
          HomeLoaded(:final data) => _HomeContent(data: data),
        },
      ),
    );
  }
}

class const _HomeContent({required final HomeData data})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        BalanceCard(balance: data.account.balance),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: null,
          child: Text(context.l10n.homeSendMoneyButton),
        ),
        const SizedBox(height: 32),
        RecentTransactions(transactions: data.recentTransactions),
      ],
    );
  }
}
