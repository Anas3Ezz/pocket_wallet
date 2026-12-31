import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:pocket_wallet/features/profile/presentation/screens/profile_view.dart';

class const ProfilePage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<ProfileCubit>();
        unawaited(cubit.load());
        return cubit;
      },
      child: const ProfileView(),
    );
  }
}
