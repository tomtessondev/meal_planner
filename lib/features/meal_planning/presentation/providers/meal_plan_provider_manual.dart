import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../recipes/data/services/ai_recipe_generator.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../../../recipes/presentation/providers/recipe_provider.dart';
import '../../../onboarding/presentation/providers/user_preferences_provider.dart';
import '../../data/services/meal_planner_service.dart';
import '../../domain/entities/meal_plan.dart';

/// Provider pour le service MealPlannerService
final mealPlannerServiceProvider = Provider<MealPlannerService>((ref) {
  final aiGenerator = ref.watch(recipeGeneratorProvider);
  return MealPlannerService(aiGenerator: aiGenerator);
});

/// Notifier pour gérer l'état du planning
class MealPlanNotifier extends StateNotifier<AsyncValue<MealPlan?>> {
  final Ref ref;

  MealPlanNotifier(this.ref) : super(const AsyncValue.data(null));

  /// Génère un nouveau planning hebdomadaire
  Future<void> generateWeeklyPlan() async {
    final preferences = ref.read(userPreferencesProvider);
    
    if (preferences == null) {
      state = AsyncValue.error(
        Exception('Les préférences utilisateur ne sont pas définies'),
        StackTrace.current,
      );
      return;
    }

    state = const AsyncValue.loading();

    try {
      final service = ref.read(mealPlannerServiceProvider);
      final plan = await service.generateWeeklyPlan(
        userId: 'current_user',
        preferences: preferences,
      );
      state = AsyncValue.data(plan);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Régénère une recette spécifique dans le planning
  Future<void> regenerateRecipe(String day) async {
    final currentPlan = state.value;
    if (currentPlan == null) return;

    final preferences = ref.read(userPreferencesProvider);
    if (preferences == null) return;

    try {
      final service = ref.read(mealPlannerServiceProvider);
      final newRecipe = await service.regenerateRecipe(
        preferences: preferences,
      );

      final mealKey = '${day}_dinner';
      final updatedMeals = Map<String, String>.from(currentPlan.meals);
      updatedMeals[mealKey] = newRecipe.id;

      final recipeIndex = currentPlan.recipes.indexWhere(
        (r) => r.id == currentPlan.meals[mealKey],
      );

      final updatedRecipes = List<Recipe>.from(currentPlan.recipes);
      if (recipeIndex != -1) {
        updatedRecipes[recipeIndex] = newRecipe;
      }

      state = AsyncValue.data(
        currentPlan.copyWith(
          meals: updatedMeals,
          recipes: updatedRecipes,
        ),
      );
    } catch (e, stack) {
      print('Erreur lors de la régénération: $e');
    }
  }

  /// Efface le planning actuel
  void clearPlan() {
    state = const AsyncValue.data(null);
  }
}

/// Provider pour le planning hebdomadaire actuel
final currentMealPlanProvider = StateNotifierProvider<MealPlanNotifier, AsyncValue<MealPlan?>>((ref) {
  return MealPlanNotifier(ref);
});

/// Provider pour obtenir la recette d'un jour spécifique
final recipeForDayProvider = Provider.family<String?, String>((ref, day) {
  final mealPlanAsync = ref.watch(currentMealPlanProvider);
  return mealPlanAsync.value?.meals['${day}_dinner'];
});

/// Provider pour vérifier si un planning existe
final hasMealPlanProvider = Provider<bool>((ref) {
  final mealPlanAsync = ref.watch(currentMealPlanProvider);
  return mealPlanAsync.value != null;
});
