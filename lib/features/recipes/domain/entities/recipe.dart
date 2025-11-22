import 'ingredient.dart';
import 'nutrition.dart';

class Recipe {
  final String id;
  final String name;
  final String imageUrl;
  final int prepTime;
  final int servings;
  final List<String> dietTags;
  final List<Ingredient> ingredients;
  final List<String> steps;
  final String difficulty;
  final String category;
  final Nutrition? nutrition;
  final bool isAIGenerated;
  final DateTime? createdAt;

  const Recipe({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.prepTime,
    required this.servings,
    required this.dietTags,
    required this.ingredients,
    required this.steps,
    required this.difficulty,
    required this.category,
    this.nutrition,
    this.isAIGenerated = false,
    this.createdAt,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String,
      prepTime: json['prepTime'] as int,
      servings: json['servings'] as int,
      dietTags: List<String>.from(json['dietTags'] as List),
      ingredients: (json['ingredients'] as List)
          .map((e) => Ingredient.fromJson(e as Map<String, dynamic>))
          .toList(),
      steps: List<String>.from(json['steps'] as List),
      difficulty: json['difficulty'] as String,
      category: json['category'] as String,
      nutrition: json['nutrition'] != null
          ? Nutrition.fromJson(json['nutrition'] as Map<String, dynamic>)
          : null,
      isAIGenerated: json['isAIGenerated'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'prepTime': prepTime,
      'servings': servings,
      'dietTags': dietTags,
      'ingredients': ingredients.map((e) => e.toJson()).toList(),
      'steps': steps,
      'difficulty': difficulty,
      'category': category,
      'nutrition': nutrition?.toJson(),
      'isAIGenerated': isAIGenerated,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  Recipe copyWith({
    String? id,
    String? name,
    String? imageUrl,
    int? prepTime,
    int? servings,
    List<String>? dietTags,
    List<Ingredient>? ingredients,
    List<String>? steps,
    String? difficulty,
    String? category,
    Nutrition? nutrition,
    bool? isAIGenerated,
    DateTime? createdAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      prepTime: prepTime ?? this.prepTime,
      servings: servings ?? this.servings,
      dietTags: dietTags ?? this.dietTags,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      difficulty: difficulty ?? this.difficulty,
      category: category ?? this.category,
      nutrition: nutrition ?? this.nutrition,
      isAIGenerated: isAIGenerated ?? this.isAIGenerated,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Recipe && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Recipe(id: $id, name: $name)';
}
