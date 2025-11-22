import '../../../recipes/domain/entities/recipe.dart';

class MealPlan {
  final String id;
  final String userId;
  final Map<String, String> meals;
  final List<Recipe> recipes; // Liste des recettes générées
  final int householdSize;
  final DateTime createdAt;

  const MealPlan({
    required this.id,
    required this.userId,
    required this.meals,
    required this.recipes,
    required this.householdSize,
    required this.createdAt,
  });

  factory MealPlan.fromJson(Map<String, dynamic> json) {
    return MealPlan(
      id: json['id'] as String,
      userId: json['userId'] as String,
      meals: Map<String, String>.from(json['meals'] as Map),
      recipes: (json['recipes'] as List?)
              ?.map((e) => Recipe.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      householdSize: json['householdSize'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'meals': meals,
      'recipes': recipes.map((e) => e.toJson()).toList(),
      'householdSize': householdSize,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  MealPlan copyWith({
    String? id,
    String? userId,
    Map<String, String>? meals,
    List<Recipe>? recipes,
    int? householdSize,
    DateTime? createdAt,
  }) {
    return MealPlan(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      meals: meals ?? this.meals,
      recipes: recipes ?? this.recipes,
      householdSize: householdSize ?? this.householdSize,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MealPlan && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'MealPlan(id: $id, userId: $userId)';
}
