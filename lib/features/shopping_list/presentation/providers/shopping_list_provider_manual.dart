import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../meal_planning/presentation/providers/meal_plan_provider_manual.dart';
import '../../data/services/shopping_list_service.dart';
import '../../domain/entities/shopping_item.dart';

/// Provider pour le service ShoppingListService
final shoppingListServiceProvider = Provider<ShoppingListService>((ref) {
  return ShoppingListService();
});

/// Notifier pour gérer l'état de la liste de courses
class ShoppingListNotifier extends StateNotifier<AsyncValue<List<ShoppingItem>>> {
  final Ref ref;

  ShoppingListNotifier(this.ref) : super(const AsyncValue.data([])) {
    // Générer la liste automatiquement quand le planning change
    ref.listen(currentMealPlanProvider, (previous, next) {
      next.whenData((mealPlan) {
        if (mealPlan != null) {
          _generateFromMealPlan();
        }
      });
    });
  }

  /// Génère la liste de courses depuis le planning actuel
  Future<void> _generateFromMealPlan() async {
    final mealPlanAsync = ref.read(currentMealPlanProvider);
    final mealPlan = mealPlanAsync.value;
    
    if (mealPlan == null) {
      state = const AsyncValue.data([]);
      return;
    }

    state = const AsyncValue.loading();

    try {
      final service = ref.read(shoppingListServiceProvider);
      final items = await service.generateShoppingList(mealPlan: mealPlan);
      state = AsyncValue.data(items);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Régénère la liste de courses
  Future<void> regenerate() async {
    await _generateFromMealPlan();
  }

  /// Coche/décoche un article
  void toggleItem(int index) {
    state.whenData((items) {
      if (index >= 0 && index < items.length) {
        final updatedItems = List<ShoppingItem>.from(items);
        updatedItems[index] = updatedItems[index].copyWith(
          checked: !updatedItems[index].checked,
        );
        state = AsyncValue.data(updatedItems);
      }
    });
  }

  /// Coche tous les articles
  void checkAll() {
    state.whenData((items) {
      final updatedItems = items.map((item) => item.copyWith(checked: true)).toList();
      state = AsyncValue.data(updatedItems);
    });
  }

  /// Décoche tous les articles
  void uncheckAll() {
    state.whenData((items) {
      final updatedItems = items.map((item) => item.copyWith(checked: false)).toList();
      state = AsyncValue.data(updatedItems);
    });
  }

  /// Supprime un article
  void removeItem(int index) {
    state.whenData((items) {
      if (index >= 0 && index < items.length) {
        final updatedItems = List<ShoppingItem>.from(items);
        updatedItems.removeAt(index);
        state = AsyncValue.data(updatedItems);
      }
    });
  }
}

/// Provider pour la liste de courses actuelle
final currentShoppingListProvider = StateNotifierProvider<ShoppingListNotifier, AsyncValue<List<ShoppingItem>>>((ref) {
  return ShoppingListNotifier(ref);
});

/// Provider pour grouper les articles par catégorie
final shoppingItemsByCategoryProvider = Provider<Map<String, List<int>>>((ref) {
  final shoppingListAsync = ref.watch(currentShoppingListProvider);
  
  return shoppingListAsync.when(
    data: (items) {
      final Map<String, List<int>> grouped = {};
      
      for (int i = 0; i < items.length; i++) {
        final category = items[i].category;
        if (!grouped.containsKey(category)) {
          grouped[category] = [];
        }
        grouped[category]!.add(i);
      }
      
      return grouped;
    },
    loading: () => {},
    error: (_, __) => {},
  );
});

/// Provider pour le nombre total d'articles
final totalItemsProvider = Provider<int>((ref) {
  final shoppingListAsync = ref.watch(currentShoppingListProvider);
  return shoppingListAsync.value?.length ?? 0;
});

/// Provider pour le nombre d'articles cochés
final checkedItemsProvider = Provider<int>((ref) {
  final shoppingListAsync = ref.watch(currentShoppingListProvider);
  return shoppingListAsync.value?.where((item) => item.checked).length ?? 0;
});

/// Provider pour la progression (0.0 à 1.0)
final shoppingProgressProvider = Provider<double>((ref) {
  final total = ref.watch(totalItemsProvider);
  final checked = ref.watch(checkedItemsProvider);
  
  if (total == 0) return 0.0;
  return checked / total;
});

/// Provider pour formater la liste pour le partage
final shoppingListForSharingProvider = Provider<String>((ref) {
  final shoppingListAsync = ref.watch(currentShoppingListProvider);
  
  return shoppingListAsync.when(
    data: (items) {
      if (items.isEmpty) return '';
      
      final service = ref.read(shoppingListServiceProvider);
      return service.formatForSharing(items);
    },
    loading: () => '',
    error: (_, __) => '',
  );
});
