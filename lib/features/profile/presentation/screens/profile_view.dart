import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/core/widgets/icon_tile.dart';
import 'package:pocket_wallet/core/widgets/load_error.dart';
import 'package:pocket_wallet/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:pocket_wallet/features/profile/presentation/widgets/logout_button.dart';
import 'package:pocket_wallet/features/profile/presentation/widgets/profile_details.dart';
import 'package:pocket_wallet/features/settings/presentation/widgets/language_selector.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

class const ProfileView({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BlocConsumer<ProfileCubit, ProfileState>(
              listener: _onStateChanged,
              builder: (context, state) => switch (state) {
                ProfileLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                ProfileError(:final failure) => LoadError(
                  failure: failure,
                  onRetry: () => context.read<ProfileCubit>().load(),
                ),
                ProfileLoaded(:final profile) => ProfileDetails(
                  profile: profile,
                ),
              },
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconTile(
                          icon: Icons.language_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            l10n.profileLanguageLabel,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const LanguageSelector(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const LogoutButton(),
          ],
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, ProfileState state) {
    if (state case ProfileLoaded(saveFailed: true)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.profileSaveNameError)),
      );
    }
  }
}
