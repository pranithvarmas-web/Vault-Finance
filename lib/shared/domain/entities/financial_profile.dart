import 'package:equatable/equatable.dart';

/// Core financial inputs captured during onboarding. Pure domain entity —
/// no serialization (see `FinancialProfileModel` in the data layer).
class FinancialProfile extends Equatable {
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

  @override
  List<Object?> get props => [
        id,
        userId,
        country,
        monthlyIncome,
        monthlyExpenses,
        totalSavings,
        totalDebt,
        monthlyEmi,
        city,
        jobTitle,
        taxRegime,
      ];
}
