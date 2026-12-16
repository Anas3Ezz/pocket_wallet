import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/app/router/app_routes.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/login_cubit.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

class const LoginView({super.key}) extends StatefulWidget {
  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String? _errorText(AppLocalizations l10n, LoginState state) =>
      switch (state) {
        LoginInvalidPhone() => l10n.loginErrorInvalidPhone,
        LoginLockedOut() => l10n.loginErrorLockedOut,
        LoginError(failure: NetworkFailure()) => l10n.loginErrorNetwork,
        LoginError(failure: ServerFailure()) => l10n.loginErrorServer,
        LoginError(failure: UnknownFailure()) => l10n.loginErrorUnknown,
        LoginIdle() || LoginSending() || LoginCodeSent() => null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.loginAppBarTitle)),
      body: BlocConsumer<LoginCubit, LoginState>(
        listener: (context, state) {
          if (state is LoginCodeSent) {
            context.go(AppRoutes.otp, extra: state.phone);
          }
        },
        builder: (context, state) {
          final sending = state is LoginSending;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
                decoration: InputDecoration(
                  labelText: l10n.loginPhoneLabel,
                  prefixText: '+20 ',
                  errorText: _errorText(l10n, state),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: sending
                    ? null
                    : () => context.read<LoginCubit>().sendCode(
                        _phoneController.text,
                      ),
                child: Text(l10n.loginSendCodeButton),
              ),
              if (sending) ...[
                const SizedBox(height: 16),
                const Center(child: CircularProgressIndicator()),
              ],
            ],
          );
        },
      ),
    );
  }
}
