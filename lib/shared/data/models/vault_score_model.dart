import '../../domain/entities/vault_score.dart';

/// Serialization model for [VaultScore] — used for local score-history storage.
class VaultScoreModel extends VaultScore {
  const VaultScoreModel({
    required super.score,
    required super.savingsRate,
    required super.debtHealth,
    required super.emergencyFund,
    required super.expenseHealth,
    required super.netWorth,
    required super.computedAt,
  });

  factory VaultScoreModel.fromEntity(VaultScore s) => VaultScoreModel(
        score: s.score,
        savingsRate: s.savingsRate,
        debtHealth: s.debtHealth,
        emergencyFund: s.emergencyFund,
        expenseHealth: s.expenseHealth,
        netWorth: s.netWorth,
        computedAt: s.computedAt,
      );

  Map<String, dynamic> toMap() => {
        'score': score,
        'savings_rate': savingsRate,
        'debt_health': debtHealth,
        'emergency_fund': emergencyFund,
        'expense_health': expenseHealth,
        'net_worth': netWorth,
        'snapshot_date': computedAt.toIso8601String().substring(0, 10),
      };

  factory VaultScoreModel.fromMap(Map<String, dynamic> map) => VaultScoreModel(
        score: (map['score'] as num).toDouble(),
        savingsRate: (map['savings_rate'] as num).toDouble(),
        debtHealth: (map['debt_health'] as num).toDouble(),
        emergencyFund: (map['emergency_fund'] as num).toDouble(),
        expenseHealth: (map['expense_health'] as num).toDouble(),
        netWorth: (map['net_worth'] as num).toDouble(),
        computedAt: DateTime.parse(map['snapshot_date']),
      );
}
