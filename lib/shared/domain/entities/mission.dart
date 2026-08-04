import 'package:equatable/equatable.dart';

/// A weekly financial mission assigned to the user.
class Mission extends Equatable {
  const Mission({
    this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.actionSteps,
    required this.estimatedImpactInr,
    required this.category,
    required this.difficulty,
    required this.weekStart,
    this.completedAt,
  });

  final String? id;
  final String userId;
  final String title;
  final String description;
  final List<String> actionSteps;
  final double estimatedImpactInr;
  final MissionCategory category;
  final MissionDifficulty difficulty;
  final DateTime weekStart;
  final DateTime? completedAt;

  bool get isCompleted => completedAt != null;

  Mission copyWith({String? id, DateTime? completedAt}) => Mission(
        id: id ?? this.id,
        userId: userId,
        title: title,
        description: description,
        actionSteps: actionSteps,
        estimatedImpactInr: estimatedImpactInr,
        category: category,
        difficulty: difficulty,
        weekStart: weekStart,
        completedAt: completedAt ?? this.completedAt,
      );

  @override
  List<Object?> get props => [
        id,
        userId,
        title,
        description,
        actionSteps,
        estimatedImpactInr,
        category,
        difficulty,
        weekStart,
        completedAt,
      ];
}

enum MissionCategory { savings, tax, debt, income }

enum MissionDifficulty { easy, medium, hard }
