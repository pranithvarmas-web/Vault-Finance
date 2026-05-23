import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../models/mission.dart';
import '../data/missions_repository.dart';

part 'missions_event.dart';
part 'missions_state.dart';

class MissionsBloc extends Bloc<MissionsEvent, MissionsState> {
  MissionsBloc({required this.repository}) : super(const MissionsInitial()) {
    on<MissionLoadRequested>(_onLoadRequested);
    on<MissionCompleteRequested>(_onCompleteRequested);
  }

  final MissionsRepository repository;

  Future<void> _onLoadRequested(
    MissionLoadRequested event,
    Emitter<MissionsState> emit,
  ) async {
    emit(const MissionsLoading());
    try {
      final mission = await repository.getCurrentMission();
      final past = repository.loadPastMissions();
      emit(MissionsLoaded(mission: mission, pastMissions: past));
    } catch (e) {
      emit(MissionsError(message: e.toString()));
    }
  }

  Future<void> _onCompleteRequested(
    MissionCompleteRequested event,
    Emitter<MissionsState> emit,
  ) async {
    final current = state;
    if (current is! MissionsLoaded) return;
    try {
      final completed = await repository.completeMission(current.mission);
      final past = repository.loadPastMissions();
      emit(MissionsLoaded(mission: completed, pastMissions: past));
    } catch (e) {
      emit(MissionsError(message: e.toString()));
    }
  }
}
