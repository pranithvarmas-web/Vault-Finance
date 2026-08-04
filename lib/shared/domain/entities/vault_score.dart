import 'package:equatable/equatable.dart';

/// Computed financial health score (0–100) and its four components.
class VaultScore extends Equatable {
  const VaultScore({
    required this.score,
    required this.savingsRate,
    required this.debtHealth,
    required this.emergencyFund,
    required this.expenseHealth,
    required this.netWorth,
    required this.computedAt,
  });

  final double score; // 0–100
  final double savingsRate; // component 0–1
  final double debtHealth; // component 0–1
  final double emergencyFund; // component 0–1
  final double expenseHealth; // component 0–1
  final double netWorth;
  final DateTime computedAt;

  String get label {
    if (score >= 86) return 'Thriving';
    if (score >= 71) return 'Stable';
    if (score >= 51) return 'Building';
    if (score >= 31) return 'Struggling';
    return 'Critical';
  }

  @override
  List<Object?> get props => [
        score,
        savingsRate,
        debtHealth,
        emergencyFund,
        expenseHealth,
        netWorth,
        computedAt,
      ];
}
