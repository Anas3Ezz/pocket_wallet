import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/app/router/app_routes.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:pocket_wallet/features/home/domain/usecases/get_home_data_usecase.dart';
import 'package:pocket_wallet/features/home/presentation/bloc/home_cubit.dart';
import 'package:pocket_wallet/features/home/presentation/widgets/balance_card.dart';
import 'package:pocket_wallet/features/home/presentation/widgets/recent_transactions.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

class const HomeView({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.homeAppBarTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: context.l10n.homeLogoutTooltip,
            onPressed: () async {
              final loggedOut = await getIt<AuthCubit>().logout();
              if (!context.mounted) return;
              if (loggedOut) {
                context.go(AppRoutes.login);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.l10n.homeLogoutError)),
                );
              }
            },
          ),
        ],
      ),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) => switch (state) {
          HomeLoading() => const Center(child: CircularProgressIndicator()),
          HomeError(:final failure) => _HomeError(failure: failure),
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

class const _HomeError({required final Failure failure})
    extends StatelessWidget {
  String _message(AppLocalizations l10n) => switch (failure) {
    NetworkFailure() => l10n.homeErrorNetwork,
    ServerFailure() => l10n.homeErrorServer,
    UnknownFailure() => l10n.homeErrorMessage,
  };

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_message(context.l10n)),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => context.read<HomeCubit>().load(),
            child: Text(context.l10n.homeRetryButton),
          ),
        ],
      ),
    );
  }
}
