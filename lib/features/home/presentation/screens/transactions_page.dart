import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/features/home/presentation/bloc/transactions_cubit.dart';
import 'package:pocket_wallet/features/home/presentation/screens/transactions_view.dart';

class const TransactionsPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<TransactionsCubit>();
        unawaited(cubit.load());
        return cubit;
      },
      child: const TransactionsView(),
    );
  }
}
