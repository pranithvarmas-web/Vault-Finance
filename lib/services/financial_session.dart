import '../models/financial_profile.dart';
import '../models/mission.dart';
import '../models/vault_score.dart';
import '../core/utils/vault_score_calculator.dart';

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
