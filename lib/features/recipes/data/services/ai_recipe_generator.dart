import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../../../recipes/domain/entities/ingredient.dart';
import '../../../recipes/domain/entities/nutrition.dart';
import '../../../onboarding/domain/entities/user_preferences.dart';

class AIRecipeGenerator {
  final String _baseUrl = 'https://api.anthropic.com/v1/messages';

  String get _apiKey => dotenv.env['ANTHROPIC_API_KEY'] ?? '';

  Future<Recipe> generateRecipe(UserPreferences preferences) async {
    if (_apiKey.isEmpty) {
      throw Exception('ANTHROPIC_API_KEY not found in .env file');
    }

    final prompt = _buildPrompt(preferences);

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'x-api-key': _apiKey,
          'anthropic-version': '2023-06-01',
          'content-type': 'application/json',
        },
        body: jsonEncode({
          'model': 'claude-3-5-sonnet-20241022',
          'max_tokens': 2048,
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            }
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['content'][0]['text'] as String;
        
        // Extract JSON from markdown code block if present
        final jsonMatch = RegExp(r'```json\s*([\s\S]*?)\s*```').firstMatch(content);
        final jsonString = jsonMatch != null ? jsonMatch.group(1)! : content;
        
        final recipeData = jsonDecode(jsonString) as Map<String, dynamic>;
        return _parseRecipe(recipeData);
      } else {
        throw Exception('Failed to generate recipe: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error generating recipe: $e');
    }
  }

  String _buildPrompt(UserPreferences preferences) {
    final dietLabel = _getDietLabel(preferences.diet);
    final budgetLabel = _getBudgetLabel(preferences.budget);

    return '''
Génère une recette de dîner en français pour ${preferences.householdSize} personne(s).

Contraintes:
- Régime alimentaire: $dietLabel
- Budget: $budgetLabel
- Temps de préparation: 20-45 minutes
- Difficulté: Facile à Moyen

Réponds UNIQUEMENT avec un objet JSON valide (sans texte avant ou après) avec cette structure exacte:

{
  "name": "Nom de la recette",
  "description": "Description courte et appétissante",
  "prepTime": 30,
  "cookTime": 20,
  "servings": ${preferences.householdSize},
  "difficulty": "Facile",
  "category": "Plat principal",
  "cuisine": "Française",
  "ingredients": [
    {
      "name": "Nom de l'ingrédient",
      "quantity": 200,
      "unit": "g"
    }
  ],
  "steps": [
    "Étape 1 détaillée",
    "Étape 2 détaillée"
  ],
  "nutrition": {
    "calories": 450,
    "protein": 25,
    "carbs": 40,
    "fat": 15,
    "fiber": 5
  },
  "tags": ["rapide", "équilibré"],
  "tips": "Conseil de chef pour réussir la recette"
}

Important:
- Adapte les quantités pour ${preferences.householdSize} personne(s)
- Respecte le budget $budgetLabel (ingrédients accessibles)
- Respecte le régime $dietLabel
- Sois créatif et propose une recette savoureuse
- Les étapes doivent être claires et détaillées
''';
  }

  Recipe _parseRecipe(Map<String, dynamic> data) {
    // Parse ingredients
    final ingredientsList = (data['ingredients'] as List)
        .map((i) => Ingredient(
              name: i['name'] as String,
              quantity: (i['quantity'] as num).toDouble(),
              unit: i['unit'] as String,
            ))
        .toList();

    // Parse steps
    final stepsList = (data['steps'] as List)
        .map((s) => s as String)
        .toList();

    // Parse nutrition
    final nutritionData = data['nutrition'] as Map<String, dynamic>;
    final nutrition = Nutrition(
      calories: (nutritionData['calories'] as num).toInt(),
      protein: (nutritionData['protein'] as num).toInt(),
      carbs: (nutritionData['carbs'] as num).toInt(),
      fat: (nutritionData['fat'] as num).toInt(),
    );

    // Parse tags
    final tagsList = (data['tags'] as List)
        .map((t) => t as String)
        .toList();

    return Recipe(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: data['name'] as String,
      imageUrl: '', // Will be added later with image generation
      prepTime: (data['prepTime'] as num).toInt(),
      servings: (data['servings'] as num).toInt(),
      dietTags: tagsList,
      ingredients: ingredientsList,
      steps: stepsList,
      difficulty: data['difficulty'] as String,
      category: data['category'] as String,
      nutrition: nutrition,
      isAIGenerated: true,
      createdAt: DateTime.now(),
    );
  }

  String _getDietLabel(String diet) {
    switch (diet) {
      case 'omnivore':
        return 'Omnivore (tous types d\'aliments)';
      case 'vegetarian':
        return 'Végétarien (sans viande ni poisson)';
      case 'vegan':
        return 'Végétalien (sans produits animaux)';
      case 'pescatarian':
        return 'Pescétarien (poisson mais pas de viande)';
      default:
        return diet;
    }
  }

  String _getBudgetLabel(String budget) {
    switch (budget) {
      case 'economique':
        return 'Économique (moins de 5€ par personne)';
      case 'moyen':
        return 'Moyen (5-10€ par personne)';
      case 'premium':
        return 'Premium (plus de 10€ par personne)';
      default:
        return budget;
    }
  }

  /// Generate multiple recipes at once for a meal plan
  Future<List<Recipe>> generateMultipleRecipes(
    UserPreferences preferences,
    int count,
  ) async {
    final recipes = <Recipe>[];
    
    for (int i = 0; i < count; i++) {
      try {
        final recipe = await generateRecipe(preferences);
        recipes.add(recipe);
        
        // Small delay to avoid rate limiting
        if (i < count - 1) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      } catch (e) {
        print('Error generating recipe ${i + 1}: $e');
        // Continue with next recipe even if one fails
      }
    }
    
    return recipes;
  }
}
