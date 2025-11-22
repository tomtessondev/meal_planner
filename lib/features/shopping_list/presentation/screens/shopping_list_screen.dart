import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../providers/shopping_list_provider_manual.dart';

class ShoppingListScreen extends ConsumerWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shoppingListAsync = ref.watch(currentShoppingListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Liste de Courses'),
        actions: [
          // Bouton partage
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              final shareText = ref.read(shoppingListForSharingProvider);
              if (shareText.isNotEmpty) {
                Share.share(shareText);
              }
            },
            tooltip: 'Partager',
          ),
          // Menu actions
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'check_all':
                  ref.read(currentShoppingListProvider.notifier).checkAll();
                  break;
                case 'uncheck_all':
                  ref.read(currentShoppingListProvider.notifier).uncheckAll();
                  break;
                case 'regenerate':
                  ref.read(currentShoppingListProvider.notifier).regenerate();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'check_all',
                child: Row(
                  children: [
                    Icon(Icons.check_box),
                    SizedBox(width: 8),
                    Text('Tout cocher'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'uncheck_all',
                child: Row(
                  children: [
                    Icon(Icons.check_box_outline_blank),
                    SizedBox(width: 8),
                    Text('Tout décocher'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'regenerate',
                child: Row(
                  children: [
                    Icon(Icons.refresh),
                    SizedBox(width: 8),
                    Text('Régénérer'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: shoppingListAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return _buildEmptyState(context);
          }

          final itemsByCategory = ref.watch(shoppingItemsByCategoryProvider);
          final totalItems = ref.watch(totalItemsProvider);
          final checkedItems = ref.watch(checkedItemsProvider);
          final progress = ref.watch(shoppingProgressProvider);

          return Column(
            children: [
              // Progress bar
              _buildProgressBar(context, progress, checkedItems, totalItems),
              
              // Liste des articles
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                  itemCount: itemsByCategory.length,
                  itemBuilder: (context, index) {
                    final category = itemsByCategory.keys.elementAt(index);
                    final categoryItems = itemsByCategory[category]!;
                    
                    return _buildCategorySection(
                      context,
                      ref,
                      category,
                      categoryItems,
                      items,
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: AppColors.error,
              ),
              const Gap(AppDimensions.spaceMedium),
              Text(
                'Erreur de chargement',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Gap(AppDimensions.spaceSmall),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar(
    BuildContext context,
    double progress,
    int checkedItems,
    int totalItems,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progression',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$checkedItems / $totalItems articles',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const Gap(AppDimensions.spaceSmall),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(
                progress == 1.0 ? AppColors.success : AppColors.primary,
              ),
            ),
          ),
          if (progress == 1.0) ...[
            const Gap(AppDimensions.spaceSmall),
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  size: 16,
                  color: AppColors.success,
                ),
                const Gap(AppDimensions.spaceXSmall),
                Text(
                  'Liste complète ! 🎉',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategorySection(
    BuildContext context,
    WidgetRef ref,
    String category,
    List<int> categoryItemIndices,
    List items,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category header
        Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.paddingSmall,
          ),
          child: Row(
            children: [
              Icon(
                _getCategoryIcon(category),
                size: 20,
                color: AppColors.primary,
              ),
              const Gap(AppDimensions.spaceSmall),
              Text(
                category,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const Gap(AppDimensions.spaceXSmall),
              Text(
                '(${categoryItemIndices.length})',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        
        // Category items
        ...categoryItemIndices.map((index) {
          final item = items[index];
          return _buildShoppingItem(context, ref, item, index);
        }),
        
        const Gap(AppDimensions.spaceMedium),
      ],
    );
  }

  Widget _buildShoppingItem(
    BuildContext context,
    WidgetRef ref,
    dynamic item,
    int index,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceSmall),
      child: CheckboxListTile(
        value: item.checked,
        onChanged: (value) {
          ref.read(currentShoppingListProvider.notifier).toggleItem(index);
        },
        title: Text(
          item.name,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            decoration: item.checked ? TextDecoration.lineThrough : null,
            color: item.checked ? AppColors.onSurfaceVariant : null,
          ),
        ),
        subtitle: Text(
          item.quantity,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        secondary: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () {
            ref.read(currentShoppingListProvider.notifier).removeItem(index);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Article supprimé'),
                duration: Duration(seconds: 2),
              ),
            );
          },
          tooltip: 'Supprimer',
        ),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: Colors.grey[300],
            ),
            const Gap(AppDimensions.spaceLarge),
            Text(
              'Liste vide',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Gap(AppDimensions.spaceSmall),
            Text(
              'Générez un planning pour créer\nvotre liste de courses',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Fruits & Légumes':
        return Icons.eco;
      case 'Viandes & Poissons':
        return Icons.set_meal;
      case 'Produits Laitiers':
        return Icons.water_drop;
      case 'Épicerie':
        return Icons.shopping_basket;
      case 'Féculents':
        return Icons.grain;
      case 'Boulangerie':
        return Icons.bakery_dining;
      case 'Surgelés':
        return Icons.ac_unit;
      case 'Boissons':
        return Icons.local_drink;
      default:
        return Icons.category;
    }
  }
}
