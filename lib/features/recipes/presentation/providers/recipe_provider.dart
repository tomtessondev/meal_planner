import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../../../recipes/data/services/ai_recipe_generator.dart';
import '../../../onboarding/domain/entities/user_preferences.dart';

// Provider for the AI recipe generator service
final recipeGeneratorProvider = Provider<AIRecipeGenerator>((ref) {
  return AIRecipeGenerator();
});

// State notifier for managing recipes
class RecipesNotifier extends StateNotifier<AsyncValue<List<Recipe>>> {
  final AIRecipeGenerator _generator;

  RecipesNotifier(this._generator) : super(const AsyncValue.loading());

  Future<void> generateRecipes(UserPreferences preferences, int count) async {
    state = const AsyncValue.loading();
    
    try {
      final recipes = await _generator.generateMultipleRecipes(preferences, count);
      state = AsyncValue.data(recipes);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void reset() {
    state = const AsyncValue.loading();
  }
}

// Provider for the recipes state
final recipesProvider = StateNotifierProvider<RecipesNotifier, AsyncValue<List<Recipe>>>((ref) {
  final generator = ref.watch(recipeGeneratorProvider);
  return RecipesNotifier(generator);
});
