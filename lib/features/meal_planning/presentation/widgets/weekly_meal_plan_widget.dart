import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../../domain/entities/meal_plan.dart';

/// Widget affichant le planning hebdomadaire
class WeeklyMealPlanWidget extends ConsumerWidget {
  final MealPlan mealPlan;
  final VoidCallback? onGenerateNew;
  final Function(String day)? onRegenerateDay;

  const WeeklyMealPlanWidget({
    super.key,
    required this.mealPlan,
    this.onGenerateNew,
    this.onRegenerateDay,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header avec titre et bouton
        _buildHeader(context),
        const SizedBox(height: AppDimensions.paddingMedium),
        
        // Liste des jours
        _buildDaysList(context),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Planning de la semaine',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${mealPlan.recipes.length} recettes',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        if (onGenerateNew != null)
          IconButton(
            onPressed: onGenerateNew,
            icon: const Icon(Icons.refresh),
            tooltip: 'Générer un nouveau planning',
          ),
      ],
    );
  }

  Widget _buildDaysList(BuildContext context) {
    final days = [
      {'key': 'monday', 'label': 'Lundi'},
      {'key': 'tuesday', 'label': 'Mardi'},
      {'key': 'wednesday', 'label': 'Mercredi'},
      {'key': 'thursday', 'label': 'Jeudi'},
      {'key': 'friday', 'label': 'Vendredi'},
    ];

    return Column(
      children: days.map((day) {
        final dayKey = day['key']!;
        final dayLabel = day['label']!;
        final recipeId = mealPlan.meals['${dayKey}_dinner'];
        final recipe = mealPlan.recipes.firstWhere(
          (r) => r.id == recipeId,
          orElse: () => mealPlan.recipes.first,
        );

        return Padding(
          padding: const EdgeInsets.only(bottom: AppDimensions.paddingMedium),
          child: _buildDayCard(context, dayLabel, dayKey, recipe),
        );
      }).toList(),
    );
  }

  Widget _buildDayCard(
    BuildContext context,
    String dayLabel,
    String dayKey,
    Recipe recipe,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: InkWell(
        onTap: () {
          // TODO: Naviguer vers les détails de la recette
        },
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          child: Row(
            children: [
              // Image de la recette
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                child: Container(
                  width: 80,
                  height: 80,
                  color: AppColors.primaryLight,
                  child: recipe.imageUrl.isNotEmpty
                      ? Image.network(
                          recipe.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
                        )
                      : _buildPlaceholderImage(),
                ),
              ),
              const SizedBox(width: AppDimensions.paddingMedium),
              
              // Informations de la recette
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dayLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      recipe.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${recipe.prepTime} min',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.people,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${recipe.servings} pers.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Bouton régénérer
              if (onRegenerateDay != null)
                IconButton(
                  onPressed: () => onRegenerateDay!(dayKey),
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Changer cette recette',
                  color: AppColors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: AppColors.primaryLight,
      child: const Icon(
        Icons.restaurant,
        size: 40,
        color: AppColors.primary,
      ),
    );
  }
}

/// Widget d'état vide (pas de planning)
class EmptyMealPlanWidget extends StatelessWidget {
  final VoidCallback? onGenerate;

  const EmptyMealPlanWidget({
    super.key,
    this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: AppDimensions.paddingLarge),
            Text(
              'Aucun planning',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingSmall),
            Text(
              'Générez votre premier planning\npour commencer',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: AppDimensions.paddingLarge),
            if (onGenerate != null)
              ElevatedButton.icon(
                onPressed: onGenerate,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Générer mon planning'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingLarge,
                    vertical: AppDimensions.paddingMedium,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Widget de chargement
class LoadingMealPlanWidget extends StatelessWidget {
  const LoadingMealPlanWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppDimensions.paddingLarge),
          Text(
            'Génération de votre planning...',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppDimensions.paddingSmall),
          Text(
            'Cela peut prendre quelques secondes',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
