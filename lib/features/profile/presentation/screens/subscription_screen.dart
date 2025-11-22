import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool _isLoading = false;
  String _selectedPlan = 'monthly';

  final List<Map<String, dynamic>> _features = [
    {'icon': Icons.restaurant_menu, 'text': 'Planning illimité (7 jours)', 'free': false},
    {'icon': Icons.auto_awesome, 'text': 'Recettes générées par IA', 'free': true},
    {'icon': Icons.shopping_cart, 'text': 'Liste de courses automatique', 'free': true},
    {'icon': Icons.favorite, 'text': 'Recettes favorites illimitées', 'free': false},
    {'icon': Icons.picture_as_pdf, 'text': 'Export PDF', 'free': false},
    {'icon': Icons.history, 'text': 'Historique illimité', 'free': false},
    {'icon': Icons.block, 'text': 'Sans publicité', 'free': false},
    {'icon': Icons.support_agent, 'text': 'Support prioritaire', 'free': false},
  ];

  Future<void> _subscribe() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate subscription process
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isLoading = false;
      });

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('🎉 Bienvenue Premium !'),
          content: const Text(
            'Votre abonnement a été activé avec succès.\n\n'
            'Profitez de toutes les fonctionnalités premium !',
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Commencer'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Passer à Premium'),
      ),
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
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                        children: [
                          // Header
                          Container(
                            padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.gradientStart, AppColors.gradientEnd],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.workspace_premium,
                                  size: 60,
                                  color: AppColors.onPrimary,
                                ),
                                const Gap(AppDimensions.spaceMedium),
                                Text(
                                  'MealPlanner Premium',
                                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                        color: AppColors.onPrimary,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                                const Gap(AppDimensions.spaceSmall),
                                Text(
                                  'Débloquez toutes les fonctionnalités',
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: AppColors.onPrimary,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),

                          const Gap(AppDimensions.spaceLarge),

                          // Plan selection
                          Text(
                            'Choisissez votre formule',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const Gap(AppDimensions.spaceSmall),

                          // Monthly plan
                          Card(
                            color: _selectedPlan == 'monthly'
                                ? AppColors.primaryContainer
                                : null,
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _selectedPlan = 'monthly';
                                });
                              },
                              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                              child: Padding(
                                padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                                child: Row(
                                  children: [
                                    Radio<String>(
                                      value: 'monthly',
                                      groupValue: _selectedPlan,
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedPlan = value!;
                                        });
                                      },
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Mensuel',
                                            style: Theme.of(context).textTheme.titleMedium,
                                          ),
                                          const Gap(AppDimensions.spaceXSmall),
                                          Text(
                                            '2,99€ / mois',
                                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                  color: AppColors.onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const Gap(AppDimensions.spaceSmall),

                          // Yearly plan
                          Card(
                            color: _selectedPlan == 'yearly'
                                ? AppColors.primaryContainer
                                : null,
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _selectedPlan = 'yearly';
                                });
                              },
                              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                              child: Stack(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                                    child: Row(
                                      children: [
                                        Radio<String>(
                                          value: 'yearly',
                                          groupValue: _selectedPlan,
                                          onChanged: (value) {
                                            setState(() {
                                              _selectedPlan = value!;
                                            });
                                          },
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Annuel',
                                                style: Theme.of(context).textTheme.titleMedium,
                                              ),
                                              const Gap(AppDimensions.spaceXSmall),
                                              Text(
                                                '29,99€ / an',
                                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                      color: AppColors.onSurfaceVariant,
                                                    ),
                                              ),
                                              const Gap(AppDimensions.spaceXSmall),
                                              Text(
                                                'Économisez 16% (2,50€/mois)',
                                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                      color: AppColors.success,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppDimensions.paddingSmall,
                                        vertical: AppDimensions.paddingXSmall,
                                      ),
                                      decoration: const BoxDecoration(
                                        color: AppColors.success,
                                        borderRadius: BorderRadius.only(
                                          topRight: Radius.circular(AppDimensions.radiusMedium),
                                          bottomLeft: Radius.circular(AppDimensions.radiusMedium),
                                        ),
                                      ),
                                      child: Text(
                                        'MEILLEURE OFFRE',
                                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                              color: AppColors.onPrimary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const Gap(AppDimensions.spaceLarge),

                          // Features list
                          Text(
                            'Fonctionnalités incluses',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const Gap(AppDimensions.spaceSmall),

                          ..._features.map((feature) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: AppDimensions.spaceSmall),
                              child: Row(
                                children: [
                                  Icon(
                                    feature['icon'] as IconData,
                                    color: feature['free'] as bool
                                        ? AppColors.onSurfaceVariant
                                        : AppColors.primary,
                                    size: AppDimensions.iconMedium,
                                  ),
                                  const Gap(AppDimensions.spaceMedium),
                                  Expanded(
                                    child: Text(
                                      feature['text'] as String,
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ),
                                  if (!(feature['free'] as bool))
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppDimensions.paddingSmall,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryContainer,
                                        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                                      ),
                                      child: Text(
                                        'PRO',
                                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }),

                          const Gap(AppDimensions.spaceLarge),

                          // Trial info
                          Container(
                            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                            decoration: BoxDecoration(
                              color: AppColors.tertiaryContainer,
                              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.info_outline,
                                  color: AppColors.tertiary,
                                ),
                                const Gap(AppDimensions.spaceMedium),
                                Expanded(
                                  child: Text(
                                    '7 jours d\'essai gratuit\nAnnulez à tout moment',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: AppColors.onTertiaryContainer,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Gap(AppDimensions.spaceLarge),
                        ],
                      ),
                    ),

                    // Subscribe button
                    Container(
                      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.outline.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FilledButton(
                            onPressed: _isLoading ? null : _subscribe,
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.onPrimary,
                                    ),
                                  )
                                : Text(
                                    _selectedPlan == 'monthly'
                                        ? 'Commencer l\'essai gratuit'
                                        : 'Commencer l\'essai gratuit',
                                  ),
                          ),
                          const Gap(AppDimensions.spaceSmall),
                          Text(
                            'Puis ${_selectedPlan == 'monthly' ? '2,99€/mois' : '29,99€/an'}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                          ),
                        ],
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
}
