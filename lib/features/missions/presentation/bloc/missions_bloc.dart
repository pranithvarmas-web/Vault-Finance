import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../shared/domain/entities/mission.dart';
import '../../domain/usecases/complete_mission.dart';
import '../../domain/usecases/get_current_mission.dart';
import '../../domain/usecases/load_past_missions.dart';

part 'missions_event.dart';
part 'missions_state.dart';

class MissionsBloc extends Bloc<MissionsEvent, MissionsState> {
  MissionsBloc(
    this._getCurrentMission,
    this._completeMission,
    this._loadPastMissions,
  ) : super(const MissionsInitial()) {
    on<MissionLoadRequested>(_onLoadRequested);
    on<MissionCompleteRequested>(_onCompleteRequested);
  }

  final GetCurrentMission _getCurrentMission;
  final CompleteMission _completeMission;
  final LoadPastMissions _loadPastMissions;

  Future<void> _onLoadRequested(
    MissionLoadRequested event,
    Emitter<MissionsState> emit,
  ) async {
    emit(const MissionsLoading());
    try {
      final mission = await _getCurrentMission(const NoParams());
      final past = await _loadPastMissions(const NoParams());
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
      final completed = await _completeMission(current.mission);
      final past = await _loadPastMissions(const NoParams());
      emit(MissionsLoaded(mission: completed, pastMissions: past));
    } catch (e) {
      emit(MissionsError(message: e.toString()));
    }
  }
}
