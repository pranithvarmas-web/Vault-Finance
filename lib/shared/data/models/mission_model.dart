import '../../domain/entities/mission.dart';

/// Serialization model for [Mission] — local JSON persistence.
class MissionModel extends Mission {
  const MissionModel({
    super.id,
    required super.userId,
    required super.title,
    required super.description,
    required super.actionSteps,
    required super.estimatedImpactInr,
    required super.category,
    required super.difficulty,
    required super.weekStart,
    super.completedAt,
  });

  factory MissionModel.fromEntity(Mission m) => MissionModel(
        id: m.id,
        userId: m.userId,
        title: m.title,
        description: m.description,
        actionSteps: m.actionSteps,
        estimatedImpactInr: m.estimatedImpactInr,
        category: m.category,
        difficulty: m.difficulty,
        weekStart: m.weekStart,
        completedAt: m.completedAt,
      );

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'title': title,
        'description': description,
        'action_steps': actionSteps,
        'estimated_impact_inr': estimatedImpactInr,
        'category': category.name,
        'difficulty': difficulty.name,
        'week_start': weekStart.toIso8601String().substring(0, 10),
        if (completedAt != null) 'completed_at': completedAt!.toIso8601String(),
      };

  factory MissionModel.fromMap(Map<String, dynamic> map) => MissionModel(
        id: map['id'],
        userId: map['user_id'],
        title: map['title'],
        description: map['description'],
        actionSteps: List<String>.from(map['action_steps'] ?? []),
        estimatedImpactInr: (map['estimated_impact_inr'] as num?)?.toDouble() ?? 0,
        category: MissionCategory.values.byName(map['category'] ?? 'savings'),
        difficulty: MissionDifficulty.values.byName(map['difficulty'] ?? 'easy'),
        weekStart: DateTime.parse(map['week_start']),
        completedAt: map['completed_at'] != null
            ? DateTime.parse(map['completed_at'])
            : null,
      );
}
