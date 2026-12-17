import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/create_pin_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/screens/create_pin_view.dart';

class const CreatePinPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CreatePinCubit>(),
      child: const CreatePinView(),
    );
  }
}
