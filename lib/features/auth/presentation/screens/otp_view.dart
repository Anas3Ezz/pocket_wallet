import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/app/router/app_routes.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/otp_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/widgets/auth_header.dart';
import 'package:pocket_wallet/features/auth/presentation/widgets/code_input.dart';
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
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: BlocConsumer<OtpCubit, OtpState>(
          listener: _onStateChanged,
          builder: (context, state) {
            final loading = state.status == OtpStatus.loading;
            final needsNewCode =
                state.status == OtpStatus.expired ||
                state.status == OtpStatus.tooManyTries;
            final errorText = _errorText(l10n, state);
            return ValueListenableBuilder<int>(
              valueListenable: _secondsSinceSent,
              builder: (context, seconds, _) {
                final expiresIn = _codeLifetimeSeconds - seconds;
                final resendIn = _resendAfterSeconds - seconds;
                final canResend =
                    !loading && resendIn <= 0 && state.resendsLeft > 0;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  children: [
                    AuthHeader(
                      icon: Icons.sms_outlined,
                      title: l10n.otpTitle,
                      subtitle: l10n.otpSentTo(_formatPhone(widget.phone)),
                    ),
                    const SizedBox(height: 40),
                    CodeInput(
                      controller: _codeController,
                      enabled: !loading && !needsNewCode && expiresIn > 0,
                      hasError: errorText != null,
                      onChanged: _onCodeChanged,
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        errorText,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Center(
                      child: _TimerPill(
                        text: expiresIn > 0
                            ? l10n.otpExpiresIn(_formatSeconds(expiresIn))
                            : l10n.otpExpired,
                        expired: expiresIn <= 0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: canResend
                            ? () =>
                                  context.read<OtpCubit>().resend(widget.phone)
                            : null,
                        child: Text(
                          resendIn > 0
                              ? l10n.otpResendIn(resendIn)
                              : l10n.otpResendButton,
                        ),
                      ),
                    ),
                    if (loading) ...[
                      const SizedBox(height: 32),
                      const Center(child: CircularProgressIndicator()),
                    ],
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class const _TimerPill({
  required final String text,
  required final bool expired,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = expired
        ? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.schedule_rounded, size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatPhone(String phone) {
  final digits = phone.substring(3);
  return '+20 ${digits.substring(0, 2)} ${digits.substring(2, 6)} '
      '${digits.substring(6)}';
}

String _formatSeconds(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
