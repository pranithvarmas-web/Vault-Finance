import '../../domain/entities/financial_profile.dart';

/// Serialization model for [FinancialProfile] — JSON (local) + Supabase mapping.
class FinancialProfileModel extends FinancialProfile {
  const FinancialProfileModel({
    super.id,
    required super.userId,
    super.country,
    required super.monthlyIncome,
    required super.monthlyExpenses,
    required super.totalSavings,
    required super.totalDebt,
    required super.monthlyEmi,
    required super.city,
    required super.jobTitle,
    required super.taxRegime,
  });

  factory FinancialProfileModel.fromEntity(FinancialProfile p) =>
      FinancialProfileModel(
        id: p.id,
        userId: p.userId,
        country: p.country,
        monthlyIncome: p.monthlyIncome,
        monthlyExpenses: p.monthlyExpenses,
        totalSavings: p.totalSavings,
        totalDebt: p.totalDebt,
        monthlyEmi: p.monthlyEmi,
        city: p.city,
        jobTitle: p.jobTitle,
        taxRegime: p.taxRegime,
      );

  /// Local SharedPreferences persistence — includes all fields.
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

  factory FinancialProfileModel.fromMap(Map<String, dynamic> map) =>
      FinancialProfileModel(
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

  factory FinancialProfileModel.fromSupabaseMap(Map<String, dynamic> map) =>
      FinancialProfileModel(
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
