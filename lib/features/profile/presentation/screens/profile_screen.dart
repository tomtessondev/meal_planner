import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import 'subscription_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth > AppDimensions.maxWidthMobile;
            final maxWidth = isTablet ? AppDimensions.maxWidthTablet : double.infinity;

            return Center(
              child: Container(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: ListView(
                  padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                  children: [
                    // User info card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                        child: Column(
                          children: [
                            // Avatar
                            CircleAvatar(
                              radius: 40,
                              backgroundColor: AppColors.primaryContainer,
                              child: Text(
                                'JD',
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      color: AppColors.primary,
                                    ),
                              ),
                            ),
                            const Gap(AppDimensions.spaceMedium),
                            Text(
                              'Jean Dupont',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const Gap(AppDimensions.spaceXSmall),
                            Text(
                              'jean.dupont@email.com',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Gap(AppDimensions.spaceLarge),

                    // Subscription section
                    Text(
                      'Abonnement',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                    ),
                    const Gap(AppDimensions.spaceSmall),

                    Card(
                      color: AppColors.primaryContainer,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const SubscriptionScreen(),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                        child: Padding(
                          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(AppDimensions.paddingSmall),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                                ),
                                child: const Icon(
                                  Icons.workspace_premium,
                                  color: AppColors.onPrimary,
                                ),
                              ),
                              const Gap(AppDimensions.spaceMedium),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Version Gratuite',
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                            color: AppColors.onPrimaryContainer,
                                          ),
                                    ),
                                    const Gap(AppDimensions.spaceXSmall),
                                    Text(
                                      '5 dîners par semaine',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: AppColors.onPrimaryContainer,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: AppColors.onPrimaryContainer,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const Gap(AppDimensions.spaceLarge),

                    // Settings section
                    Text(
                      'Paramètres',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                    ),
                    const Gap(AppDimensions.spaceSmall),

                    _buildSettingsTile(
                      context,
                      icon: Icons.person_outline,
                      title: 'Informations personnelles',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Fonctionnalité à venir')),
                        );
                      },
                    ),

                    _buildSettingsTile(
                      context,
                      icon: Icons.restaurant_menu_outlined,
                      title: 'Préférences alimentaires',
                      subtitle: 'Omnivore • 2 personnes • Moyen',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Fonctionnalité à venir')),
                        );
                      },
                    ),

                    _buildSettingsTile(
                      context,
                      icon: Icons.block_outlined,
                      title: 'Ingrédients exclus',
                      subtitle: 'Aucun',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Fonctionnalité à venir')),
                        );
                      },
                    ),

                    _buildSettingsTile(
                      context,
                      icon: Icons.notifications_outlined,
                      title: 'Notifications',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Fonctionnalité à venir')),
                        );
                      },
                    ),

                    const Gap(AppDimensions.spaceLarge),

                    // About section
                    Text(
                      'À propos',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                    ),
                    const Gap(AppDimensions.spaceSmall),

                    _buildSettingsTile(
                      context,
                      icon: Icons.help_outline,
                      title: 'Aide et support',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Fonctionnalité à venir')),
                        );
                      },
                    ),

                    _buildSettingsTile(
                      context,
                      icon: Icons.description_outlined,
                      title: 'Conditions d\'utilisation',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Fonctionnalité à venir')),
                        );
                      },
                    ),

                    _buildSettingsTile(
                      context,
                      icon: Icons.privacy_tip_outlined,
                      title: 'Politique de confidentialité',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Fonctionnalité à venir')),
                        );
                      },
                    ),

                    _buildSettingsTile(
                      context,
                      icon: Icons.info_outline,
                      title: 'À propos de MealPlanner',
                      subtitle: 'Version 1.0.0',
                      onTap: () {
                        showAboutDialog(
                          context: context,
                          applicationName: 'MealPlanner',
                          applicationVersion: '1.0.0',
                          applicationIcon: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                            ),
                            child: const Icon(
                              Icons.restaurant_menu,
                              color: AppColors.primary,
                              size: 30,
                            ),
                          ),
                        );
                      },
                    ),

                    const Gap(AppDimensions.spaceLarge),

                    // Logout button
                    OutlinedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Déconnexion'),
                            content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Annuler'),
                              ),
                              FilledButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Déconnexion réussie')),
                                  );
                                },
                                child: const Text('Déconnexion'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Se déconnecter'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                      ),
                    ),

                    const Gap(AppDimensions.spaceLarge),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceSmall),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
