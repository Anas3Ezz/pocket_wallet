part of 'profile_cubit.dart';

sealed class ProfileState {
  const ProfileState();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded(this.profile, {this.saveFailed = false});

  final Profile profile;
  final bool saveFailed;
}

final class ProfileError extends ProfileState {
  const ProfileError(this.failure);

  final Failure failure;
}
