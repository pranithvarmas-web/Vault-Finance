import '../../../../core/usecase/usecase.dart';
import '../../../../shared/domain/entities/mission.dart';
import '../repositories/missions_repository.dart';

class CompleteMission implements UseCase<Mission, Mission> {
  const CompleteMission(this._repository);

  final MissionsRepository _repository;

  @override
  Future<Mission> call(Mission mission) => _repository.completeMission(mission);
}
