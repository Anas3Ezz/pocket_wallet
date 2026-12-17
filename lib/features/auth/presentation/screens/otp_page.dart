import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/otp_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/screens/otp_view.dart';

class const OtpPage({required final String phone, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OtpCubit>(),
      child: OtpView(phone: phone),
    );
  }
}
