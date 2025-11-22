import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../recipes/presentation/screens/recipe_generation_screen.dart';
import '../../../shopping_list/presentation/screens/shopping_list_screen.dart';
import '../../../onboarding/presentation/providers/user_preferences_provider.dart';
import '../providers/meal_plan_provider_manual.dart';
import '../widgets/weekly_meal_plan_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final int householdSize;
  final String diet;
  final String budget;

  const HomeScreen({
    super.key,
    required this.householdSize,
    required this.diet,
    required this.budget,
  });

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Générer le planning au démarrage si pas déjà fait
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final hasPlan = ref.read(hasMealPlanProvider);
      if (!hasPlan) {
        _generateMealPlan();
      }
    });
  }

  Future<void> _generateMealPlan() async {
    try {
      await ref.read(currentMealPlanProvider.notifier).generateWeeklyPlan();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✨ Planning généré avec succès !'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _regenerateDay(String day) async {
    try {
      await ref.read(currentMealPlanProvider.notifier).regenerateRecipe(day);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✨ Recette régénérée !'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mealPlanAsync = ref.watch(currentMealPlanProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Planning'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _generateMealPlan,
            tooltip: 'Régénérer le planning',
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ShoppingListScreen(),
                ),
              );
            },
            tooltip: 'Liste de courses',
          ),
          IconButton(
            icon: const Icon(Icons.person_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
            tooltip: 'Profil',
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth > AppDimensions.maxWidthMobile;
            final maxWidth = isTablet ? AppDimensions.maxWidthTablet : double.infinity;

            return Center(
              child: Container(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: RefreshIndicator(
                  onRefresh: _generateMealPlan,
                  child: mealPlanAsync.when(
                    data: (mealPlan) {
                      if (mealPlan == null) {
                        return EmptyMealPlanWidget(
                          onGenerate: _generateMealPlan,
                        );
                      }

                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header
                            _buildHeader(context),
                            const Gap(AppDimensions.spaceLarge),
                            
                            // Planning widget
                            WeeklyMealPlanWidget(
                              mealPlan: mealPlan,
                              onGenerateNew: _generateMealPlan,
                              onRegenerateDay: _regenerateDay,
                            ),
                          ],
                        ),
                      );
                    },
                    loading: () => const LoadingMealPlanWidget(),
                    error: (error, stack) => _buildErrorWidget(error),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const RecipeGenerationScreen(),
            ),
          );
        },
        icon: const Icon(Icons.auto_awesome),
        label: const Text('Générer des recettes'),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bonjour ! 👋',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const Gap(AppDimensions.spaceSmall),
        Text(
          '${widget.householdSize} ${widget.householdSize == 1 ? 'personne' : 'personnes'} • ${_getDietLabel(widget.diet)} • ${_getBudgetLabel(widget.budget)}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorWidget(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: AppColors.error,
            ),
            const Gap(AppDimensions.spaceLarge),
            Text(
              'Oups ! Une erreur est survenue',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const Gap(AppDimensions.spaceSmall),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const Gap(AppDimensions.spaceLarge),
            ElevatedButton.icon(
              onPressed: _generateMealPlan,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  String _getDietLabel(String diet) {
    switch (diet) {
      case 'omnivore':
        return 'Omnivore';
      case 'vegetarian':
        return 'Végétarien';
      case 'vegan':
        return 'Végétalien';
      case 'pescatarian':
        return 'Pescétarien';
      default:
        return diet;
    }
  }

  String _getBudgetLabel(String budget) {
    switch (budget) {
      case 'economique':
        return 'Économique';
      case 'moyen':
        return 'Moyen';
      case 'premium':
        return 'Premium';
      default:
        return budget;
    }
  }
}
