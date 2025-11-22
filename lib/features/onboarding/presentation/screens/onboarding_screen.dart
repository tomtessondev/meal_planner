import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../meal_planning/presentation/screens/home_screen.dart';
import '../../domain/entities/user_preferences.dart';
import '../providers/user_preferences_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // User selections
  int? _householdSize;
  String? _diet;
  String? _budget;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Save user preferences to provider
      final preferences = UserPreferences(
        householdSize: _householdSize!,
        diet: _diet!,
        budget: _budget!,
      );
      ref.read(userPreferencesProvider.notifier).setPreferences(preferences);

      // Navigate to home screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => HomeScreen(
            householdSize: _householdSize!,
            diet: _diet!,
            budget: _budget!,
          ),
        ),
      );
    }
  }

  bool _canProceed() {
    switch (_currentPage) {
      case 0:
        return _householdSize != null;
      case 1:
        return _diet != null;
      case 2:
        return _budget != null;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth > AppDimensions.maxWidthMobile;
            final maxWidth = isTablet ? AppDimensions.maxWidthTablet : double.infinity;

            return Center(
              child: Container(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Column(
                  children: [
                    // Progress indicator
                    Padding(
                      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                      child: Row(
                        children: List.generate(
                          3,
                          (index) => Expanded(
                            child: Container(
                              height: 4,
                              margin: EdgeInsets.only(
                                right: index < 2 ? AppDimensions.paddingSmall : 0,
                              ),
                              decoration: BoxDecoration(
                                color: index <= _currentPage
                                    ? AppColors.primary
                                    : AppColors.outlineVariant,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Content
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        onPageChanged: (page) {
                          setState(() {
                            _currentPage = page;
                          });
                        },
                        children: [
                          _buildHouseholdSizePage(),
                          _buildDietPage(),
                          _buildBudgetPage(),
                        ],
                      ),
                    ),

                    // Next button
                    Padding(
                      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                      child: FilledButton(
                        onPressed: _canProceed() ? _nextPage : null,
                        child: Text(
                          _currentPage == 2 ? 'Commencer' : 'Suivant',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHouseholdSizePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '👨‍👩‍👧‍👦',
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const Gap(AppDimensions.spaceMedium),
          Text(
            'Combien êtes-vous à la maison ?',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const Gap(AppDimensions.spaceSmall),
          Text(
            'Cela nous aidera à ajuster les quantités',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
          ),
          const Gap(AppDimensions.spaceLarge),
          Wrap(
            spacing: AppDimensions.spaceSmall,
            runSpacing: AppDimensions.spaceSmall,
            children: [1, 2, 3, 4, 5, 6].map((size) {
              final isSelected = _householdSize == size;
              return ChoiceChip(
                label: Text('$size ${size == 1 ? 'personne' : 'personnes'}'),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _householdSize = size;
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDietPage() {
    final diets = [
      {'value': 'omnivore', 'label': '🍖 Omnivore', 'desc': 'Tout type d\'aliments'},
      {'value': 'vegetarian', 'label': '🥗 Végétarien', 'desc': 'Sans viande ni poisson'},
      {'value': 'vegan', 'label': '🌱 Végétalien', 'desc': 'Sans produits animaux'},
      {'value': 'pescatarian', 'label': '🐟 Pescétarien', 'desc': 'Poisson mais pas de viande'},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🍽️',
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const Gap(AppDimensions.spaceMedium),
          Text(
            'Quel est votre régime alimentaire ?',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const Gap(AppDimensions.spaceSmall),
          Text(
            'Nous adapterons les recettes à vos préférences',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
          ),
          const Gap(AppDimensions.spaceLarge),
          ...diets.map((diet) {
            final isSelected = _diet == diet['value'];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spaceSmall),
              child: Card(
                elevation: isSelected ? 4 : 1,
                color: isSelected ? AppColors.primaryContainer : null,
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _diet = diet['value'] as String;
                    });
                  },
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                diet['label'] as String,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: isSelected
                                          ? AppColors.onPrimaryContainer
                                          : null,
                                    ),
                              ),
                              const Gap(AppDimensions.spaceXSmall),
                              Text(
                                diet['desc'] as String,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: isSelected
                                          ? AppColors.onPrimaryContainer
                                          : AppColors.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.primary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBudgetPage() {
    final budgets = [
      {'value': 'economique', 'label': '💰 Économique', 'desc': 'Moins de 5€ par personne'},
      {'value': 'moyen', 'label': '💵 Moyen', 'desc': '5-10€ par personne'},
      {'value': 'premium', 'label': '💎 Premium', 'desc': 'Plus de 10€ par personne'},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '💳',
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const Gap(AppDimensions.spaceMedium),
          Text(
            'Quel est votre budget ?',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const Gap(AppDimensions.spaceSmall),
          Text(
            'Nous proposerons des recettes adaptées',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
          ),
          const Gap(AppDimensions.spaceLarge),
          ...budgets.map((budget) {
            final isSelected = _budget == budget['value'];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spaceSmall),
              child: Card(
                elevation: isSelected ? 4 : 1,
                color: isSelected ? AppColors.primaryContainer : null,
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _budget = budget['value'] as String;
                    });
                  },
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                budget['label'] as String,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: isSelected
                                          ? AppColors.onPrimaryContainer
                                          : null,
                                    ),
                              ),
                              const Gap(AppDimensions.spaceXSmall),
                              Text(
                                budget['desc'] as String,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: isSelected
                                          ? AppColors.onPrimaryContainer
                                          : AppColors.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.primary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
