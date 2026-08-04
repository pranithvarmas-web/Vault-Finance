import '../../../../core/usecase/usecase.dart';
import '../../../../shared/domain/entities/mission.dart';
import '../repositories/missions_repository.dart';

class GetCurrentMission implements UseCase<Mission, NoParams> {
  const GetCurrentMission(this._repository);

  final MissionsRepository _repository;

  @override
  Future<Mission> call(NoParams params) => _repository.getCurrentMission();
}
