class VaultScore {
  final double score;           // 0–100
  final double savingsRate;     // component 0–1
  final double debtHealth;      // component 0–1
  final double emergencyFund;   // component 0–1
  final double expenseHealth;   // component 0–1
  final double netWorth;
  final DateTime computedAt;

  const VaultScore({
    required this.score,
    required this.savingsRate,
    required this.debtHealth,
    required this.emergencyFund,
    required this.expenseHealth,
    required this.netWorth,
    required this.computedAt,
  });

  String get label {
    if (score >= 86) return 'Thriving';
    if (score >= 71) return 'Stable';
    if (score >= 51) return 'Building';
    if (score >= 31) return 'Struggling';
    return 'Critical';
  }

  Map<String, dynamic> toMap() => {
    'score': score,
    'savings_rate': savingsRate,
    'debt_health': debtHealth,
    'emergency_fund': emergencyFund,
    'expense_health': expenseHealth,
    'net_worth': netWorth,
    'snapshot_date': computedAt.toIso8601String().substring(0, 10),
  };

  factory VaultScore.fromMap(Map<String, dynamic> map) => VaultScore(
    score: (map['score'] as num).toDouble(),
    savingsRate: (map['savings_rate'] as num).toDouble(),
    debtHealth: (map['debt_health'] as num).toDouble(),
    emergencyFund: (map['emergency_fund'] as num).toDouble(),
    expenseHealth: (map['expense_health'] as num).toDouble(),
    netWorth: (map['net_worth'] as num).toDouble(),
    computedAt: DateTime.parse(map['snapshot_date']),
  );
}
