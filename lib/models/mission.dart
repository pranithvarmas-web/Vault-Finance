class Mission {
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

  factory Mission.fromMap(Map<String, dynamic> map) => Mission(
    id: map['id'],
    userId: map['user_id'],
    title: map['title'],
    description: map['description'],
    actionSteps: List<String>.from(map['action_steps'] ?? []),
    estimatedImpactInr: (map['estimated_impact_inr'] as num?)?.toDouble() ?? 0,
    category: MissionCategory.values.byName(map['category'] ?? 'savings'),
    difficulty: MissionDifficulty.values.byName(map['difficulty'] ?? 'easy'),
    weekStart: DateTime.parse(map['week_start']),
    completedAt: map['completed_at'] != null ? DateTime.parse(map['completed_at']) : null,
  );
}

enum MissionCategory { savings, tax, debt, income }

enum MissionDifficulty { easy, medium, hard }
