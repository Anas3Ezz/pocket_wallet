import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/app/router/app_routes.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/create_pin_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/widgets/auth_header.dart';
import 'package:pocket_wallet/features/auth/presentation/widgets/pin_pad.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

const _pinLength = 6;

class const CreatePinView({super.key}) extends StatefulWidget {
  @override
  State<CreatePinView> createState() => _CreatePinViewState();
}

class _CreatePinViewState extends State<CreatePinView> {
  String _pin = '';

  void _onPinChanged(String pin) {
    setState(() => _pin = pin);
    if (pin.length != _pinLength) return;
    final cubit = context.read<CreatePinCubit>();
    switch (cubit.state.step) {
      case CreatePinStep.enter:
        cubit.enterPin(pin);
      case CreatePinStep.confirm:
        unawaited(cubit.confirmPin(pin));
    }
  }

  void _onStateChanged(BuildContext context, CreatePinState state) {
    if (state.status == CreatePinStatus.saved) {
      getIt<AuthCubit>().pinSaved();
      context.go(AppRoutes.home);
      return;
    }
    if (state.status != CreatePinStatus.saving) setState(() => _pin = '');
  }

  String? _errorText(AppLocalizations l10n, CreatePinState state) =>
      switch (state.status) {
        CreatePinStatus.weakPin => l10n.createPinErrorWeak,
        CreatePinStatus.mismatch => l10n.createPinErrorMismatch,
        CreatePinStatus.error => switch (state.failure) {
          NetworkFailure() => l10n.createPinErrorNetwork,
          ServerFailure() => l10n.createPinErrorServer,
          UnknownFailure() || null => l10n.createPinErrorUnknown,
        },
        CreatePinStatus.idle ||
        CreatePinStatus.saving ||
        CreatePinStatus.saved => null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<CreatePinCubit, CreatePinState>(
          listener: _onStateChanged,
          builder: (context, state) {
            final saving = state.status == CreatePinStatus.saving;
            final errorText = _errorText(l10n, state);
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AuthHeader(
                            icon: Icons.lock_outline_rounded,
                            title: state.step == CreatePinStep.enter
                                ? l10n.createPinEnterTitle
                                : l10n.createPinConfirmTitle,
                            subtitle: l10n.createPinSubtitle,
                          ),
                          const SizedBox(height: 24),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 24),
                            child: SizedBox(
                              width: double.infinity,
                              child: saving
                                  ? const Center(
                                      heightFactor: 1,
                                      child: SizedBox.square(
                                        dimension: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      errorText ?? '',
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: theme.colorScheme.error,
                                          ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PinPad(
                    value: _pin,
                    enabled: !saving,
                    hasError: errorText != null && _pin.isEmpty,
                    onChanged: _onPinChanged,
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
