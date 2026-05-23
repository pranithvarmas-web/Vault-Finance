part of 'home_bloc.dart';

abstract class HomeState {
  const HomeState();
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  const HomeLoaded({
    required this.profile,
    required this.score,
    required this.gaps,
    this.scoreHistory = const [],
  });

  final FinancialProfile profile;
  final VaultScore score;
  final List<FinancialGap> gaps;
  final List<VaultScore> scoreHistory;
}

class HomeError extends HomeState {
  const HomeError({required this.message});
  final String message;
}
