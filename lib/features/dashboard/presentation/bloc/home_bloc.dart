import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../shared/domain/entities/financial_gap.dart';
import '../../../../shared/domain/entities/financial_profile.dart';
import '../../../../shared/domain/entities/vault_score.dart';
import '../../domain/usecases/load_dashboard.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._loadDashboard) : super(const HomeInitial()) {
    on<HomeDashboardLoaded>(_onDashboardLoaded);
    on<HomeRefreshRequested>(_onRefreshRequested);
  }

  final LoadDashboard _loadDashboard;

  Future<void> _onDashboardLoaded(
    HomeDashboardLoaded event,
    Emitter<HomeState> emit,
  ) async {
    emit(const HomeLoading());
    try {
      final data = await _loadDashboard(const NoParams());
      if (data == null) {
        emit(const HomeError(message: 'No financial data found.'));
        return;
      }
      emit(HomeLoaded(
        profile: data.profile,
        score: data.score,
        gaps: data.gaps,
        scoreHistory: data.scoreHistory,
      ));
    } catch (e) {
      emit(HomeError(message: e.toString()));
    }
  }

  Future<void> _onRefreshRequested(
    HomeRefreshRequested event,
    Emitter<HomeState> emit,
  ) async {
    add(const HomeDashboardLoaded());
  }
}
