import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/app/router/app_routes.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/otp_cubit.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

const _codeLength = 6;
const _codeLifetimeSeconds = 120;
const _resendAfterSeconds = 60;

class const OtpView({required final String phone, super.key})
    extends StatefulWidget {
  @override
  State<OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<OtpView> {
  final _codeController = TextEditingController();
  final _secondsSinceSent = ValueNotifier<int>(0);
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _secondsSinceSent.value++;
      if (_secondsSinceSent.value == _codeLifetimeSeconds) {
        context.read<OtpCubit>().codeExpired();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _secondsSinceSent.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _onCodeChanged(String code) {
    if (code.length != _codeLength) return;
    unawaited(context.read<OtpCubit>().verify(phone: widget.phone, code: code));
  }

  void _onStateChanged(BuildContext context, OtpState state) {
    switch (state.status) {
      case OtpStatus.pinRequired:
        getIt<AuthCubit>().codeVerified(hasPin: false);
        context.go(AppRoutes.createPin);
      case OtpStatus.authenticated:
        getIt<AuthCubit>().codeVerified(hasPin: true);
        context.go(AppRoutes.home);
      case OtpStatus.lockedOut:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.loginErrorLockedOut)),
        );
        context.go(AppRoutes.login);
      case OtpStatus.wrongCode || OtpStatus.error:
        _codeController.clear();
      case OtpStatus.codeResent:
        _codeController.clear();
        _secondsSinceSent.value = 0;
      case OtpStatus.idle ||
          OtpStatus.loading ||
          OtpStatus.expired ||
          OtpStatus.tooManyTries:
        break;
    }
  }

  String? _errorText(AppLocalizations l10n, OtpState state) =>
      switch (state.status) {
        OtpStatus.wrongCode => l10n.otpErrorWrongCode,
        OtpStatus.expired => l10n.otpErrorExpired,
        OtpStatus.tooManyTries => l10n.otpErrorTooManyTries,
        OtpStatus.error => switch (state.failure) {
          NetworkFailure() => l10n.otpErrorNetwork,
          ServerFailure() => l10n.otpErrorServer,
          UnknownFailure() || null => l10n.otpErrorUnknown,
        },
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.otpAppBarTitle)),
      body: BlocConsumer<OtpCubit, OtpState>(
        listener: _onStateChanged,
        builder: (context, state) {
          final loading = state.status == OtpStatus.loading;
          final needsNewCode =
              state.status == OtpStatus.expired ||
              state.status == OtpStatus.tooManyTries;
          return ValueListenableBuilder<int>(
            valueListenable: _secondsSinceSent,
            builder: (context, seconds, _) {
              final expiresIn = _codeLifetimeSeconds - seconds;
              final resendIn = _resendAfterSeconds - seconds;
              final canResend =
                  !loading && resendIn <= 0 && state.resendsLeft > 0;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(l10n.otpSentTo(widget.phone)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _codeController,
                    enabled: !loading && !needsNewCode && expiresIn > 0,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(_codeLength),
                    ],
                    onChanged: _onCodeChanged,
                    decoration: InputDecoration(
                      labelText: l10n.otpCodeLabel,
                      errorText: _errorText(l10n, state),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    expiresIn > 0
                        ? l10n.otpExpiresIn(_formatSeconds(expiresIn))
                        : l10n.otpExpired,
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: canResend
                        ? () => context.read<OtpCubit>().resend(widget.phone)
                        : null,
                    child: Text(
                      resendIn > 0
                          ? l10n.otpResendIn(resendIn)
                          : l10n.otpResendButton,
                    ),
                  ),
                  if (loading) const Center(child: CircularProgressIndicator()),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

String _formatSeconds(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
