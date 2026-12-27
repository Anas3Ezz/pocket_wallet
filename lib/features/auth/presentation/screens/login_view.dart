import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/app/router/app_routes.dart';
import 'package:pocket_wallet/core/error/failure_message.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/login_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/widgets/auth_header.dart';
import 'package:pocket_wallet/features/settings/presentation/widgets/language_button.dart';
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
        LoginError(:final failure) => failure.message(l10n),
        LoginIdle() || LoginSending() || LoginCodeSent() => null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(actions: const [LanguageButton()]),
      body: SafeArea(
        child: BlocConsumer<LoginCubit, LoginState>(
          listener: (context, state) {
            if (state is LoginCodeSent) {
              context.go(AppRoutes.otp, extra: state.phone);
            }
          },
          builder: (context, state) {
            final sending = state is LoginSending;
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      children: [
                        AuthHeader(
                          icon: Icons.account_balance_wallet_rounded,
                          title: l10n.loginTitle,
                          subtitle: l10n.loginSubtitle,
                        ),
                        const SizedBox(height: 40),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            style: Theme.of(context).textTheme.titleMedium,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(11),
                            ],
                            decoration: InputDecoration(
                              hintText: l10n.loginPhoneLabel,
                              prefixText: '\u{1F1EA}\u{1F1EC}  +20  ',
                              errorText: _errorText(l10n, state),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: sending
                        ? null
                        : () => context.read<LoginCubit>().sendCode(
                            _phoneController.text,
                          ),
                    child: sending
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : Text(l10n.loginSendCodeButton),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
