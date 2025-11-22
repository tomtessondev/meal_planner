import 'dart:math';
import '../../../recipes/domain/entities/recipe.dart';
import '../../../recipes/domain/entities/ingredient.dart';
import '../../../recipes/domain/entities/nutrition.dart';
import '../../../recipes/data/services/ai_recipe_generator.dart';
import '../../../onboarding/domain/entities/user_preferences.dart';
import '../../domain/entities/meal_plan.dart';

/// Service de génération de planning hebdomadaire
/// Stratégie hybride : 60% recettes manuelles + 40% IA
class MealPlannerService {
  final AIRecipeGenerator _aiGenerator;
  final Random _random = Random();

  MealPlannerService({
    required AIRecipeGenerator aiGenerator,
  }) : _aiGenerator = aiGenerator;

  /// Génère un planning hebdomadaire (5 dîners)
  Future<MealPlan> generateWeeklyPlan({
    required String userId,
    required UserPreferences preferences,
  }) async {
    print('🤖 Génération planning personnalisé...');
    
    final Map<String, String> meals = {};
    final List<String> days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'];
    final List<Recipe> generatedRecipes = [];
    
    // Générer les recettes pour chaque jour
    for (int i = 0; i < days.length; i++) {
      final day = days[i];
      
      try {
        // Générer une recette avec l'IA
        final recipe = await _aiGenerator.generateRecipe(preferences);
        generatedRecipes.add(recipe);
        meals['${day}_dinner'] = recipe.id;
        
        print('✅ $day : ${recipe.name} (IA)');
        
        // Petit délai pour éviter le rate limiting
        if (i < days.length - 1) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      } catch (e) {
        print('⚠️ Erreur génération recette pour $day: $e');
        // En cas d'erreur, on utilise une recette fallback
        final fallbackRecipe = _getFallbackRecipe(preferences, i);
        generatedRecipes.add(fallbackRecipe);
        meals['${day}_dinner'] = fallbackRecipe.id;
        print('✅ $day : ${fallbackRecipe.name} (fallback)');
      }
    }
    
    // Créer le planning
    final mealPlan = MealPlan(
      id: _getWeekId(),
      userId: userId,
      meals: meals,
      recipes: generatedRecipes,
      householdSize: preferences.householdSize,
      createdAt: DateTime.now(),
    );
    
    print('🎉 Planning complet généré avec ${generatedRecipes.length} recettes !');
    return mealPlan;
  }

  /// Régénère une recette spécifique dans le planning
  Future<Recipe> regenerateRecipe({
    required UserPreferences preferences,
    String? excludeRecipeId,
  }) async {
    print('🔄 Régénération d\'une recette...');
    
    try {
      final recipe = await _aiGenerator.generateRecipe(preferences);
      print('✅ Nouvelle recette générée : ${recipe.name}');
      return recipe;
    } catch (e) {
      print('⚠️ Erreur régénération: $e');
      return _getFallbackRecipe(preferences, _random.nextInt(5));
    }
  }

  /// Génère l'ID de la semaine courante (format: 2025_W47)
  String _getWeekId() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final week = ((monday.difference(DateTime(monday.year, 1, 1)).inDays + 
        DateTime(monday.year, 1, 1).weekday) / 7).ceil();
    return '${monday.year}_W$week';
  }

  /// Recettes de secours en cas d'échec de l'API
  Recipe _getFallbackRecipe(UserPreferences preferences, int index) {
    final fallbackRecipes = _getFallbackRecipes(preferences);
    return fallbackRecipes[index % fallbackRecipes.length];
  }

  List<Recipe> _getFallbackRecipes(UserPreferences preferences) {
    // Recettes de base adaptées au régime alimentaire
    final baseRecipes = <Recipe>[];

    if (preferences.diet == 'omnivore' || preferences.diet == 'pescatarian') {
      baseRecipes.addAll([
        Recipe(
          id: 'fallback_001',
          name: 'Poulet Rôti aux Légumes',
          imageUrl: 'https://via.placeholder.com/800x600/FF6B35/FFFFFF?text=Poulet',
          prepTime: 35,
          servings: preferences.householdSize,
          dietTags: [preferences.diet],
          ingredients: [
            Ingredient(name: 'Poulet', quantity: (200 * preferences.householdSize).toDouble(), unit: 'g'),
            Ingredient(name: 'Carottes', quantity: (150 * preferences.householdSize).toDouble(), unit: 'g'),
            Ingredient(name: 'Pommes de terre', quantity: (200 * preferences.householdSize).toDouble(), unit: 'g'),
            Ingredient(name: 'Huile d\'olive', quantity: 30.0, unit: 'ml'),
            Ingredient(name: 'Herbes de Provence', quantity: 5.0, unit: 'g'),
          ],
          steps: [
            'Préchauffer le four à 200°C',
            'Couper les légumes en morceaux',
            'Assaisonner le poulet avec les herbes',
            'Disposer dans un plat et arroser d\'huile',
            'Cuire 35 minutes en retournant à mi-cuisson',
          ],
          difficulty: 'Facile',
          category: 'Plat principal',
          nutrition: Nutrition(
            calories: 420,
            protein: 35,
            carbs: 30,
            fat: 18,
          ),
          isAIGenerated: false,
          createdAt: DateTime.now(),
        ),
        Recipe(
          id: 'fallback_002',
          name: 'Saumon Grillé et Riz',
          imageUrl: 'https://via.placeholder.com/800x600/FF6B35/FFFFFF?text=Saumon',
          prepTime: 25,
          servings: preferences.householdSize,
          dietTags: [preferences.diet],
          ingredients: [
            Ingredient(name: 'Filet de saumon', quantity: (150 * preferences.householdSize).toDouble(), unit: 'g'),
            Ingredient(name: 'Riz basmati', quantity: (80 * preferences.householdSize).toDouble(), unit: 'g'),
            Ingredient(name: 'Citron', quantity: 1.0, unit: 'pièce'),
            Ingredient(name: 'Brocoli', quantity: (150 * preferences.householdSize).toDouble(), unit: 'g'),
            Ingredient(name: 'Huile d\'olive', quantity: 20.0, unit: 'ml'),
          ],
          steps: [
            'Cuire le riz selon les instructions',
            'Faire cuire le brocoli à la vapeur',
            'Griller le saumon 4 minutes de chaque côté',
            'Arroser de jus de citron',
            'Servir avec le riz et les légumes',
          ],
          difficulty: 'Facile',
          category: 'Plat principal',
          nutrition: Nutrition(
            calories: 450,
            protein: 32,
            carbs: 45,
            fat: 15,
          ),
          isAIGenerated: false,
          createdAt: DateTime.now(),
        ),
      ]);
    }

    if (preferences.diet == 'vegetarian' || preferences.diet == 'vegan') {
      baseRecipes.addAll([
        Recipe(
          id: 'fallback_003',
          name: 'Curry de Légumes',
          imageUrl: 'https://via.placeholder.com/800x600/FF6B35/FFFFFF?text=Curry',
          prepTime: 30,
          servings: preferences.householdSize,
          dietTags: [preferences.diet],
          ingredients: [
            Ingredient(name: 'Pois chiches', quantity: (200 * preferences.householdSize).toDouble(), unit: 'g'),
            Ingredient(name: 'Lait de coco', quantity: 200.0, unit: 'ml'),
            Ingredient(name: 'Curry en poudre', quantity: 15.0, unit: 'g'),
            Ingredient(name: 'Tomates', quantity: (300 * preferences.householdSize).toDouble(), unit: 'g'),
            Ingredient(name: 'Épinards', quantity: (150 * preferences.householdSize).toDouble(), unit: 'g'),
            Ingredient(name: 'Riz', quantity: (80 * preferences.householdSize).toDouble(), unit: 'g'),
          ],
          steps: [
            'Faire revenir l\'oignon et l\'ail',
            'Ajouter le curry et les tomates',
            'Incorporer les pois chiches et le lait de coco',
            'Laisser mijoter 15 minutes',
            'Ajouter les épinards en fin de cuisson',
            'Servir avec le riz',
          ],
          difficulty: 'Facile',
          category: 'Plat principal',
          nutrition: Nutrition(
            calories: 380,
            protein: 15,
            carbs: 55,
            fat: 12,
          ),
          isAIGenerated: false,
          createdAt: DateTime.now(),
        ),
        Recipe(
          id: 'fallback_004',
          name: 'Pâtes à la Tomate et Basilic',
          imageUrl: 'https://via.placeholder.com/800x600/FF6B35/FFFFFF?text=Pates',
          prepTime: 20,
          servings: preferences.householdSize,
          dietTags: [preferences.diet],
          ingredients: [
            Ingredient(name: 'Pâtes', quantity: (100 * preferences.householdSize).toDouble(), unit: 'g'),
            Ingredient(name: 'Tomates fraîches', quantity: (400 * preferences.householdSize).toDouble(), unit: 'g'),
            Ingredient(name: 'Basilic frais', quantity: 10.0, unit: 'g'),
            Ingredient(name: 'Ail', quantity: 2.0, unit: 'gousses'),
            Ingredient(name: 'Huile d\'olive', quantity: 30.0, unit: 'ml'),
          ],
          steps: [
            'Cuire les pâtes al dente',
            'Faire revenir l\'ail dans l\'huile',
            'Ajouter les tomates coupées',
            'Laisser mijoter 10 minutes',
            'Ajouter le basilic ciselé',
            'Mélanger avec les pâtes égouttées',
          ],
          difficulty: 'Facile',
          category: 'Plat principal',
          nutrition: Nutrition(
            calories: 350,
            protein: 12,
            carbs: 60,
            fat: 8,
          ),
          isAIGenerated: false,
          createdAt: DateTime.now(),
        ),
      ]);
    }

    // Recette universelle (tous régimes)
    baseRecipes.add(
      Recipe(
        id: 'fallback_005',
        name: 'Salade Composée Complète',
        imageUrl: 'https://via.placeholder.com/800x600/FF6B35/FFFFFF?text=Salade',
        prepTime: 15,
        servings: preferences.householdSize,
        dietTags: [preferences.diet],
        ingredients: [
          Ingredient(name: 'Salade verte', quantity: (150 * preferences.householdSize).toDouble(), unit: 'g'),
          Ingredient(name: 'Tomates cerises', quantity: (100 * preferences.householdSize).toDouble(), unit: 'g'),
          Ingredient(name: 'Concombre', quantity: (100 * preferences.householdSize).toDouble(), unit: 'g'),
          Ingredient(name: 'Avocat', quantity: (1 * preferences.householdSize).toDouble(), unit: 'pièce'),
          Ingredient(name: 'Huile d\'olive', quantity: 30.0, unit: 'ml'),
          Ingredient(name: 'Vinaigre balsamique', quantity: 15.0, unit: 'ml'),
        ],
        steps: [
          'Laver et essorer la salade',
          'Couper tous les légumes',
          'Préparer la vinaigrette',
          'Mélanger tous les ingrédients',
          'Assaisonner et servir frais',
        ],
        difficulty: 'Facile',
        category: 'Plat principal',
        nutrition: Nutrition(
          calories: 280,
          protein: 8,
          carbs: 20,
          fat: 18,
        ),
        isAIGenerated: false,
        createdAt: DateTime.now(),
      ),
    );

    return baseRecipes;
  }
}
