part of 'missions_bloc.dart';

abstract class MissionsEvent {
  const MissionsEvent();
}

class MissionLoadRequested extends MissionsEvent {
  const MissionLoadRequested();
}

class MissionCompleteRequested extends MissionsEvent {
  const MissionCompleteRequested();
}
