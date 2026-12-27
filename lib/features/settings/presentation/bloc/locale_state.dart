part of 'locale_cubit.dart';

final class LocaleState {
  const LocaleState({this.language, this.failure});

  final AppLanguage? language;
  final Failure? failure;
}
