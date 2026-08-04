import '../../../../core/usecase/usecase.dart';
import '../../../../shared/domain/entities/mission.dart';
import '../repositories/missions_repository.dart';

class LoadPastMissions implements UseCase<List<Mission>, NoParams> {
  const LoadPastMissions(this._repository);

  final MissionsRepository _repository;

  @override
  Future<List<Mission>> call(NoParams params) async =>
      _repository.loadPastMissions();
}
