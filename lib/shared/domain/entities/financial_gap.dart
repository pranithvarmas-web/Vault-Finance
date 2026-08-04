import 'package:equatable/equatable.dart';

/// A shortfall in the user's finances, surfaced from the Vault Score.
class FinancialGap extends Equatable {
  const FinancialGap({
    required this.type,
    required this.title,
    required this.detail,
    required this.impactInr,
    required this.category,
  });

  final GapType type;
  final String title;
  final String detail;
  final double impactInr;
  final String category; // 'leaking' | 'missing'

  @override
  List<Object?> get props => [type, title, detail, impactInr, category];
}

enum GapType { lowSavings, noEmergencyFund, highDebt, highExpenses }
