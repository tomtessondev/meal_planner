import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../onboarding/domain/entities/user_preferences.dart';
import '../../../onboarding/presentation/providers/user_preferences_provider.dart';
import '../providers/recipe_provider.dart';
import '../../domain/entities/recipe.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

class RecipeGenerationScreen extends ConsumerStatefulWidget {
  const RecipeGenerationScreen({super.key});

  @override
  ConsumerState<RecipeGenerationScreen> createState() => _RecipeGenerationScreenState();
}

class _RecipeGenerationScreenState extends ConsumerState<RecipeGenerationScreen> {
  int _recipeCount = 5;

  @override
  void initState() {
    super.initState();
    // Generate recipes when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _generateRecipes();
    });
  }

  void _generateRecipes() {
    final preferences = ref.read(userPreferencesProvider);
    if (preferences != null) {
      ref.read(recipesProvider.notifier).generateRecipes(preferences, _recipeCount);
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipesAsync = ref.watch(recipesProvider);
    final preferences = ref.watch(userPreferencesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Generated Recipes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: preferences != null ? _generateRecipes : null,
            tooltip: 'Regenerate recipes',
          ),
        ],
      ),
      body: recipesAsync.when(
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: AppDimensions.paddingLarge),
              Text(
                'Generating personalized recipes...',
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingLarge),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: AppColors.error,
                ),
                const SizedBox(height: AppDimensions.paddingLarge),
                Text(
                  'Failed to generate recipes',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppDimensions.paddingMedium),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppDimensions.paddingLarge),
                ElevatedButton.icon(
                  onPressed: _generateRecipes,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
        data: (recipes) => recipes.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.restaurant_menu,
                      size: 64,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: AppDimensions.paddingLarge),
                    const Text('No recipes generated'),
                    const SizedBox(height: AppDimensions.paddingMedium),
                    ElevatedButton(
                      onPressed: _generateRecipes,
                      child: const Text('Generate Recipes'),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                    child: Row(
                      children: [
                        const Text('Number of recipes:'),
                        const SizedBox(width: AppDimensions.paddingMedium),
                        DropdownButton<int>(
                          value: _recipeCount,
                          items: [3, 5, 7, 10].map((count) {
                            return DropdownMenuItem(
                              value: count,
                              child: Text('$count'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _recipeCount = value;
                              });
                            }
                          },
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: _generateRecipes,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Regenerate'),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                      itemCount: recipes.length,
                      itemBuilder: (context, index) {
                        final recipe = recipes[index];
                        return _RecipeCard(recipe: recipe);
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;

  const _RecipeCard({required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingMedium),
      child: InkWell(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => _RecipeDetailDialog(recipe: recipe),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      recipe.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingSmall,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusSmall),
                    ),
                    child: Text(
                      recipe.category,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.paddingMedium),
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.timer_outlined,
                    label: '${recipe.prepTime} min',
                  ),
                  const SizedBox(width: AppDimensions.paddingSmall),
                  if (recipe.nutrition != null)
                    _InfoChip(
                      icon: Icons.local_fire_department_outlined,
                      label: '${recipe.nutrition!.calories} cal',
                    ),
                  const SizedBox(width: AppDimensions.paddingSmall),
                  _InfoChip(
                    icon: Icons.restaurant_outlined,
                    label: '${recipe.servings} servings',
                  ),
                  const SizedBox(width: AppDimensions.paddingSmall),
                  _InfoChip(
                    icon: Icons.signal_cellular_alt,
                    label: recipe.difficulty,
                  ),
                ],
              ),
              if (recipe.dietTags.isNotEmpty) ...[
                const SizedBox(height: AppDimensions.paddingSmall),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: recipe.dietTags.map((tag) {
                    return Chip(
                      label: Text(
                        tag,
                        style: const TextStyle(fontSize: 11),
                      ),
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSmall,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusSmall),
        border: Border.all(color: AppColors.outline.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeDetailDialog extends StatelessWidget {
  final Recipe recipe;

  const _RecipeDetailDialog({required this.recipe});

  String _formatIngredient(ingredient) {
    return '${ingredient.quantity} ${ingredient.unit} ${ingredient.name}';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Column(
          children: [
            AppBar(
              title: Text(recipe.name),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _InfoChip(
                          icon: Icons.timer_outlined,
                          label: 'Prep: ${recipe.prepTime} min',
                        ),
                        const SizedBox(width: AppDimensions.paddingSmall),
                        _InfoChip(
                          icon: Icons.signal_cellular_alt,
                          label: recipe.difficulty,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.paddingSmall),
                    Row(
                      children: [
                        if (recipe.nutrition != null) ...[
                          _InfoChip(
                            icon: Icons.local_fire_department_outlined,
                            label: '${recipe.nutrition!.calories} cal',
                          ),
                          const SizedBox(width: AppDimensions.paddingSmall),
                        ],
                        _InfoChip(
                          icon: Icons.restaurant_outlined,
                          label: '${recipe.servings} servings',
                        ),
                      ],
                    ),
                    if (recipe.nutrition != null) ...[
                      const SizedBox(height: AppDimensions.paddingMedium),
                      Text(
                        'Nutrition (per serving)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppDimensions.paddingSmall),
                      Row(
                        children: [
                          _NutritionInfo(label: 'Protein', value: '${recipe.nutrition!.protein}g'),
                          const SizedBox(width: AppDimensions.paddingMedium),
                          _NutritionInfo(label: 'Carbs', value: '${recipe.nutrition!.carbs}g'),
                          const SizedBox(width: AppDimensions.paddingMedium),
                          _NutritionInfo(label: 'Fat', value: '${recipe.nutrition!.fat}g'),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppDimensions.paddingLarge),
                    Text(
                      'Ingredients',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppDimensions.paddingMedium),
                    ...recipe.ingredients.map((ingredient) => Padding(
                          padding: const EdgeInsets.only(bottom: AppDimensions.paddingSmall),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ', style: TextStyle(fontSize: 18)),
                              Expanded(child: Text(_formatIngredient(ingredient))),
                            ],
                          ),
                        )),
                    const SizedBox(height: AppDimensions.paddingLarge),
                    Text(
                      'Instructions',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppDimensions.paddingMedium),
                    ...recipe.steps.asMap().entries.map((entry) {
                      final index = entry.key;
                      final step = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppDimensions.paddingMedium),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppDimensions.paddingSmall),
                            Expanded(child: Text(step)),
                          ],
                        ),
                      );
                    }),
                    if (recipe.dietTags.isNotEmpty) ...[
                      const SizedBox(height: AppDimensions.paddingLarge),
                      Text(
                        'Dietary Information',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppDimensions.paddingMedium),
                      Wrap(
                        spacing: AppDimensions.paddingSmall,
                        runSpacing: AppDimensions.paddingSmall,
                        children: recipe.dietTags.map((tag) {
                          return Chip(label: Text(tag));
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NutritionInfo extends StatelessWidget {
  final String label;
  final String value;

  const _NutritionInfo({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
