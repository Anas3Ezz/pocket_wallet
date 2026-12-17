import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/app/router/app_routes.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/create_pin_cubit.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

const _pinLength = 6;

class const CreatePinView({super.key}) extends StatefulWidget {
  @override
  State<CreatePinView> createState() => _CreatePinViewState();
}

class _CreatePinViewState extends State<CreatePinView> {
  final _pinController = TextEditingController();

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _onPinChanged(String pin) {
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
    if (state.status != CreatePinStatus.saving) _pinController.clear();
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
    return Scaffold(
      appBar: AppBar(title: Text(l10n.createPinAppBarTitle)),
      body: BlocConsumer<CreatePinCubit, CreatePinState>(
        listener: _onStateChanged,
        builder: (context, state) {
          final saving = state.status == CreatePinStatus.saving;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                state.step == CreatePinStep.enter
                    ? l10n.createPinEnterTitle
                    : l10n.createPinConfirmTitle,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _pinController,
                enabled: !saving,
                obscureText: true,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(_pinLength),
                ],
                onChanged: _onPinChanged,
                decoration: InputDecoration(
                  labelText: l10n.createPinLabel,
                  errorText: _errorText(l10n, state),
                ),
              ),
              if (saving) ...[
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
