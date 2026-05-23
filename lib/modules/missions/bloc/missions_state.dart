part of 'missions_bloc.dart';

abstract class MissionsState {
  const MissionsState();
}

class MissionsInitial extends MissionsState {
  const MissionsInitial();
}

class MissionsLoading extends MissionsState {
  const MissionsLoading();
}

class MissionsLoaded extends MissionsState {
  const MissionsLoaded({
    required this.mission,
    this.pastMissions = const [],
  });
  final Mission mission;
  final List<Mission> pastMissions;
}

class MissionsError extends MissionsState {
  const MissionsError({required this.message});
  final String message;
}
