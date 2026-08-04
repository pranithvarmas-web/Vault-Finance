import '../../shared/domain/entities/financial_gap.dart';
import '../../shared/domain/entities/financial_profile.dart';
import '../../shared/domain/entities/mission.dart';
import '../../shared/domain/entities/vault_score.dart';
import '../../shared/domain/services/vault_score_calculator.dart';

/// In-memory session cache shared across features (profile, computed score,
/// gaps, current mission). Populated on sign-in / onboarding, cleared on logout.
class FinancialSession {
  FinancialSession._();
  static final FinancialSession instance = FinancialSession._();

  String? userId;
  FinancialProfile? profile;
  VaultScore? score;
  List<FinancialGap> gaps = [];
  Mission? currentMission;

  void setProfile(FinancialProfile p) {
    profile = p;
    score = VaultScoreCalculator.compute(p);
    gaps = VaultScoreCalculator.computeGaps(p, score!);
  }

  bool get hasData => profile != null && score != null;

  void clear() {
    userId = null;
    profile = null;
    score = null;
    gaps = [];
    currentMission = null;
  }
}
