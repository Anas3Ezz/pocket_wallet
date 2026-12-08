part of 'home_cubit.dart';

sealed class HomeState {
  const HomeState();
}

final class HomeLoading extends HomeState {
  const HomeLoading();
}

final class HomeLoaded extends HomeState {
  const HomeLoaded(this.data);

  final HomeData data;
}

final class HomeError extends HomeState {
  const HomeError(this.failure);

  final Failure failure;
}
