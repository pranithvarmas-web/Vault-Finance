import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../models/financial_profile.dart';
import '../../../models/vault_score.dart';
import '../../../core/utils/vault_score_calculator.dart';
import '../data/home_repository.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({required this.repository}) : super(const HomeInitial()) {
    on<HomeDashboardLoaded>(_onDashboardLoaded);
    on<HomeRefreshRequested>(_onRefreshRequested);
  }

  final HomeRepository repository;

  Future<void> _onDashboardLoaded(
    HomeDashboardLoaded event,
    Emitter<HomeState> emit,
  ) async {
    emit(const HomeLoading());
    try {
      final data = repository.getDashboardData();
      if (data == null) {
        emit(const HomeError(message: 'No financial data found.'));
        return;
      }
      // Save today's snapshot (skipped if already saved today)
      await repository.saveScoreSnapshot(data.score);
      final history = repository.loadScoreHistory();
      emit(HomeLoaded(
        profile: data.profile,
        score: data.score,
        gaps: data.gaps,
        scoreHistory: history,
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
