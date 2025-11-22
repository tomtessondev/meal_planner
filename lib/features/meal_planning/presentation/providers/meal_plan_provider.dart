import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../recipes/data/services/ai_recipe_generator.dart';
import '../../../recipes/presentation/providers/recipe_provider.dart';
import '../../../onboarding/presentation/providers/user_preferences_provider.dart';
import '../../data/services/meal_planner_service.dart';
import '../../domain/entities/meal_plan.dart';

part 'meal_plan_provider.g.dart';

/// Provider pour le service MealPlannerService
@riverpod
MealPlannerService mealPlannerService(MealPlannerServiceRef ref) {
  final aiGenerator = ref.watch(recipeGeneratorProvider);
  return MealPlannerService(aiGenerator: aiGenerator);
}

/// Provider pour le planning hebdomadaire actuel
@riverpod
class CurrentMealPlan extends _$CurrentMealPlan {
  @override
  Future<MealPlan?> build() async {
    // Au démarrage, pas de planning chargé
    return null;
  }

  /// Génère un nouveau planning hebdomadaire
  Future<void> generateWeeklyPlan() async {
    // Récupérer les préférences utilisateur
    final preferences = ref.read(userPreferencesProvider);
    
    if (preferences == null) {
      throw Exception('Les préférences utilisateur ne sont pas définies');
    }

    // Mettre en état de chargement
    state = const AsyncValue.loading();

    // Générer le planning
    state = await AsyncValue.guard(() async {
      final service = ref.read(mealPlannerServiceProvider);
      return await service.generateWeeklyPlan(
        userId: 'current_user', // TODO: Remplacer par l'ID utilisateur réel
        preferences: preferences,
      );
    });
  }

  /// Régénère une recette spécifique dans le planning
  Future<void> regenerateRecipe(String day) async {
    final currentPlan = state.value;
    if (currentPlan == null) return;

    final preferences = ref.read(userPreferencesProvider);
    if (preferences == null) return;

    try {
      // Générer une nouvelle recette
      final service = ref.read(mealPlannerServiceProvider);
      final newRecipe = await service.regenerateRecipe(
        preferences: preferences,
      );

      // Mettre à jour le planning
      final mealKey = '${day}_dinner';
      final updatedMeals = Map<String, String>.from(currentPlan.meals);
      updatedMeals[mealKey] = newRecipe.id;

      // Remplacer la recette dans la liste
      final recipeIndex = currentPlan.recipes.indexWhere(
        (r) => r.id == currentPlan.meals[mealKey],
      );

      final updatedRecipes = List.from(currentPlan.recipes);
      if (recipeIndex != -1) {
        updatedRecipes[recipeIndex] = newRecipe;
      }

      // Mettre à jour l'état
      state = AsyncValue.data(
        currentPlan.copyWith(
          meals: updatedMeals,
          recipes: updatedRecipes,
        ),
      );
    } catch (e, stackTrace) {
      // En cas d'erreur, on garde le planning actuel
      print('Erreur lors de la régénération: $e');
    }
  }

  /// Efface le planning actuel
  void clearPlan() {
    state = const AsyncValue.data(null);
  }
}

/// Provider pour obtenir la recette d'un jour spécifique
@riverpod
Future<String?> recipeForDay(RecipeForDayRef ref, String day) async {
  final mealPlan = await ref.watch(currentMealPlanProvider.future);
  if (mealPlan == null) return null;
  
  return mealPlan.meals['${day}_dinner'];
}

/// Provider pour vérifier si un planning existe
@riverpod
bool hasMealPlan(HasMealPlanRef ref) {
  final mealPlanAsync = ref.watch(currentMealPlanProvider);
  return mealPlanAsync.value != null;
}
