# AI Recipe Generation Feature Guide

## Overview

The MealPlanner app now includes an AI-powered recipe generation feature that creates personalized recipes based on user preferences using Anthropic's Claude API.

## Features

### ✨ Key Capabilities

1. **Personalized Recipe Generation**
   - Generates recipes based on user preferences (diet, budget, household size)
   - Considers dietary restrictions and allergies
   - Adapts to budget constraints
   - Adjusts serving sizes for household

2. **Rich Recipe Information**
   - Complete ingredient lists with quantities and units
   - Step-by-step cooking instructions
   - Nutritional information (calories, protein, carbs, fat)
   - Preparation time and difficulty level
   - Dietary tags (vegetarian, vegan, gluten-free, etc.)

3. **User-Friendly Interface**
   - Loading states with progress indicators
   - Error handling with retry functionality
   - Recipe cards with key information at a glance
   - Detailed recipe view with full instructions
   - Ability to generate 3, 5, 7, or 10 recipes at once
   - Refresh to regenerate recipes

## Setup Instructions

### 1. Anthropic API Key Configuration

Before using the recipe generation feature, you need to configure your Anthropic API key:

1. The `.env` file already exists in the `meal_planner` directory
2. Update your Anthropic API key:
   ```
   ANTHROPIC_API_KEY=sk-ant-your-actual-api-key-here
   ```
3. Save the file

**Important:** Never commit your `.env` file to version control. It's already included in `.gitignore`.

### 2. Get an Anthropic API Key

If you don't have an Anthropic API key:

1. Go to [Anthropic Console](https://console.anthropic.com/)
2. Sign up or log in
3. Navigate to API Keys section
4. Create a new API key
5. Copy the key and add it to your `.env` file

**Note:** Anthropic API usage is not free. Check their [pricing page](https://www.anthropic.com/pricing) for current rates.

### 3. Install Dependencies

```bash
cd meal_planner
flutter pub get
```

## Architecture

### Domain Layer

**Entities:**
- `Recipe`: Main recipe entity with all recipe information
- `Ingredient`: Ingredient with quantity and unit
- `Nutrition`: Nutritional information per serving
- `UserPreferences`: User dietary preferences and constraints

**Location:** `lib/features/recipes/domain/entities/`

### Data Layer

**Services:**
- `AIRecipeGenerator`: Handles Anthropic Claude API communication
  - Constructs prompts based on user preferences
  - Parses JSON responses
  - Handles errors and retries
  - Generates single or multiple recipes

**Location:** `lib/features/recipes/data/services/`

### Presentation Layer

**Providers (Riverpod):**
- `userPreferencesProvider`: Manages user preferences globally
- `recipesProvider`: Manages recipe generation state (loading, error, data)

**Screens:**
- `RecipeGenerationScreen`: Main screen for generating and viewing recipes
  - Recipe list view
  - Recipe detail dialog
  - Loading and error states

**Location:** `lib/features/recipes/presentation/`

## Usage Flow

### 1. User Onboarding

When users complete onboarding, their preferences are saved:

```dart
final preferences = UserPreferences(
  householdSize: 4,
  diet: 'vegetarian',
  budget: 'moyen',
);
ref.read(userPreferencesProvider.notifier).setPreferences(preferences);
```

### 2. Generate Recipes

From the home screen, users tap "Générer des recettes" button:

```dart
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => const RecipeGenerationScreen(),
  ),
);
```

### 3. Recipe Generation Process

The `RecipeGenerationScreen` automatically:
1. Reads user preferences from the provider
2. Calls the AI recipe generator
3. Displays loading state
4. Shows generated recipes or error message

### 4. View Recipe Details

Users can tap any recipe card to view:
- Full ingredient list
- Step-by-step instructions
- Nutritional breakdown
- Preparation time and difficulty

## API Integration

### Anthropic Claude API Call

The `AIRecipeGenerator` service:

```dart
Future<Recipe> generateRecipe(UserPreferences preferences) async {
  // 1. Construct prompt with user preferences
  final prompt = _buildPrompt(preferences);
  
  // 2. Call Anthropic Claude API
  final response = await http.post(
    Uri.parse('https://api.anthropic.com/v1/messages'),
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
  
  // 3. Parse and return recipe
  return _parseRecipe(recipeData);
}
```

### Prompt Engineering

The system uses carefully crafted prompts to ensure:
- Consistent JSON structure
- Accurate nutritional information
- Appropriate difficulty levels
- Realistic preparation times
- Proper ingredient quantities

## Error Handling

The implementation includes comprehensive error handling:

1. **API Errors**: Network issues, rate limits, invalid responses
2. **Parsing Errors**: Malformed JSON, missing fields
3. **User Feedback**: Clear error messages with retry options

Example error handling:

```dart
try {
  final recipes = await _generator.generateMultipleRecipes(preferences, count);
  state = AsyncValue.data(recipes);
} catch (error, stackTrace) {
  state = AsyncValue.error(error, stackTrace);
}
```

## Testing

### Manual Testing Checklist

- [ ] Complete onboarding flow
- [ ] Navigate to recipe generation screen
- [ ] Verify loading state appears
- [ ] Check recipes are generated successfully
- [ ] Tap recipe card to view details
- [ ] Verify all recipe information is displayed
- [ ] Test refresh functionality
- [ ] Test different recipe counts (3, 5, 7, 10)
- [ ] Test error handling (invalid API key)
- [ ] Test retry functionality

### Test Different Preferences

Test with various user preferences:
- Different diets (omnivore, vegetarian, vegan, pescatarian)
- Different budgets (economique, moyen, premium)
- Different household sizes (1-6 people)

## Cost Considerations

### Anthropic API Costs

- Model: Claude 3.5 Sonnet
- Approximate cost per recipe: $0.01-0.02 USD
- Generating 5 recipes: ~$0.05-0.10 USD

**Recommendations:**
1. Implement caching for generated recipes
2. Add rate limiting for API calls
3. Consider using Claude 3 Haiku for lower costs
4. Monitor API usage in Anthropic Console

## Future Enhancements

### Potential Improvements

1. **Recipe Caching**
   - Store generated recipes locally
   - Reduce API calls
   - Faster loading times

2. **Recipe Favorites**
   - Allow users to save favorite recipes
   - Build personal recipe collection

3. **Shopping List Generation**
   - Generate shopping lists from recipes
   - Combine ingredients from multiple recipes

4. **Meal Planning**
   - Create weekly meal plans
   - Schedule recipes for specific days

5. **Recipe Customization**
   - Adjust serving sizes
   - Substitute ingredients
   - Modify cooking methods

6. **Social Features**
   - Share recipes with friends
   - Rate and review recipes
   - Community recipe collection

## Troubleshooting

### Common Issues

**Issue: "Failed to generate recipes"**
- Check your Anthropic API key is correct
- Verify you have API credits available
- Check your internet connection
- Review Anthropic API status

**Issue: Recipes not loading**
- Ensure user preferences are set (complete onboarding)
- Check console for error messages
- Verify `.env` file is properly configured

**Issue: Malformed recipe data**
- This is rare but can happen with API responses
- Use the refresh button to regenerate
- Report persistent issues

### Debug Mode

To enable debug logging, modify `ai_recipe_generator.dart`:

```dart
void _logDebug(String message) {
  if (kDebugMode) {
    print('[AIRecipeGenerator] $message');
  }
}
```

## Support

For issues or questions:
1. Check this documentation
2. Review error messages in the app
3. Check Anthropic API status at [status.anthropic.com](https://status.anthropic.com)
4. Review console logs for detailed errors

## License

This feature is part of the MealPlanner app. See the main LICENSE file for details.
