part of 'home_bloc.dart';

abstract class HomeEvent {
  const HomeEvent();
}

class HomeDashboardLoaded extends HomeEvent {
  const HomeDashboardLoaded();
}

class HomeRefreshRequested extends HomeEvent {
  const HomeRefreshRequested();
}
