class FinancialProfile {
  final String? id;
  final String userId;
  final String country;
  final double monthlyIncome;
  final double monthlyExpenses;
  final double totalSavings;
  final double totalDebt;
  final double monthlyEmi;
  final String city;
  final String jobTitle;
  final String taxRegime; // 'old' or 'new'

  const FinancialProfile({
    this.id,
    required this.userId,
    this.country = 'IN',
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.totalSavings,
    required this.totalDebt,
    required this.monthlyEmi,
    required this.city,
    required this.jobTitle,
    required this.taxRegime,
  });

  double get monthlySavings => monthlyIncome - monthlyExpenses - monthlyEmi;
  double get annualIncome => monthlyIncome * 12;

  FinancialProfile copyWith({
    String? id,
    String? userId,
    String? country,
    double? monthlyIncome,
    double? monthlyExpenses,
    double? totalSavings,
    double? totalDebt,
    double? monthlyEmi,
    String? city,
    String? jobTitle,
    String? taxRegime,
  }) {
    return FinancialProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      country: country ?? this.country,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      monthlyExpenses: monthlyExpenses ?? this.monthlyExpenses,
      totalSavings: totalSavings ?? this.totalSavings,
      totalDebt: totalDebt ?? this.totalDebt,
      monthlyEmi: monthlyEmi ?? this.monthlyEmi,
      city: city ?? this.city,
      jobTitle: jobTitle ?? this.jobTitle,
      taxRegime: taxRegime ?? this.taxRegime,
    );
  }

  /// Used for local SharedPreferences persistence — includes all fields.
  Map<String, dynamic> toMap() => {
    'user_id': userId,
    'country': country,
    'monthly_income': monthlyIncome,
    'monthly_expenses': monthlyExpenses,
    'total_savings': totalSavings,
    'total_debt': totalDebt,
    'monthly_emi': monthlyEmi,
    'city': city,
    'job_title': jobTitle,
    'tax_regime': taxRegime,
  };

  Map<String, dynamic> toSupabaseMap({int? vaultScore}) => {
    'user_id': userId,
    'monthly_income': monthlyIncome,
    'monthly_expenses': monthlyExpenses,
    'total_savings': totalSavings,
    'total_debt': totalDebt,
    'monthly_emi': monthlyEmi,
    'city': city,
    'job_title': jobTitle,
    'tax_regime': taxRegime,
    'vault_score': vaultScore,
    'onboarding_complete': true,
  };

  /// Restore full profile from local SharedPreferences JSON.
  factory FinancialProfile.fromMap(Map<String, dynamic> map) => FinancialProfile(
    id: map['id'],
    userId: map['user_id'] ?? '',
    country: map['country'] ?? 'IN',
    monthlyIncome: (map['monthly_income'] as num).toDouble(),
    monthlyExpenses: (map['monthly_expenses'] as num).toDouble(),
    totalSavings: (map['total_savings'] as num).toDouble(),
    totalDebt: (map['total_debt'] as num).toDouble(),
    monthlyEmi: (map['monthly_emi'] as num).toDouble(),
    city: map['city'] ?? '',
    jobTitle: map['job_title'] ?? '',
    taxRegime: map['tax_regime'] ?? 'new',
  );

  factory FinancialProfile.fromSupabaseMap(Map<String, dynamic> map) =>
      FinancialProfile(
        id: map['id'],
        userId: map['user_id'] ?? '',
        monthlyIncome: (map['monthly_income'] as num?)?.toDouble() ?? 0,
        monthlyExpenses: (map['monthly_expenses'] as num?)?.toDouble() ?? 0,
        totalSavings: (map['total_savings'] as num?)?.toDouble() ?? 0,
        totalDebt: (map['total_debt'] as num?)?.toDouble() ?? 0,
        monthlyEmi: (map['monthly_emi'] as num?)?.toDouble() ?? 0,
        city: map['city'] as String? ?? '',
        jobTitle: map['job_title'] as String? ?? '',
        taxRegime: map['tax_regime'] as String? ?? 'new',
      );
}
