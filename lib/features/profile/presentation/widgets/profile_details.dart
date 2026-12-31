import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/core/phone/phone_formatter.dart';
import 'package:pocket_wallet/core/widgets/brand_card.dart';
import 'package:pocket_wallet/features/profile/domain/entities/profile.dart';
import 'package:pocket_wallet/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:pocket_wallet/features/profile/presentation/widgets/edit_name_dialog.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

class const ProfileDetails({required final Profile profile, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return BrandCard(
      child: Row(
        children: [
          _Avatar(name: profile.name),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatPhone(profile.phone),
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            style: IconButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.16),
            ),
            tooltip: context.l10n.profileEditNameTitle,
            onPressed: () => _editName(context),
            icon: const Icon(Icons.edit_rounded, size: 20),
          ),
        ],
      ),
    );
  }

  Future<void> _editName(BuildContext context) async {
    final cubit = context.read<ProfileCubit>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => EditNameDialog(name: profile.name),
    );
    if (name != null) await cubit.saveName(name);
  }
}

class const _Avatar({required final String name}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
      ),
      child: ExcludeSemantics(
        child: Text(
          _initials(name),
          textScaler: TextScaler.noScaling,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

String _initials(String name) => name
    .split(' ')
    .where((word) => word.isNotEmpty)
    .take(2)
    .map((word) => word.characters.first.toUpperCase())
    .join('\u200C');
