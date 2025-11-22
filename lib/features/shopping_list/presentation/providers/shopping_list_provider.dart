import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../meal_planning/presentation/providers/meal_plan_provider.dart';
import '../../data/services/shopping_list_service.dart';
import '../../domain/entities/shopping_item.dart';

part 'shopping_list_provider.g.dart';

/// Provider pour le service ShoppingListService
@riverpod
ShoppingListService shoppingListService(ShoppingListServiceRef ref) {
  return ShoppingListService();
}

/// Provider pour la liste de courses actuelle
@riverpod
class CurrentShoppingList extends _$CurrentShoppingList {
  @override
  Future<List<ShoppingItem>> build() async {
    // Générer automatiquement la liste si un planning existe
    final mealPlan = await ref.watch(currentMealPlanProvider.future);
    
    if (mealPlan == null) {
      return [];
    }
    
    final service = ref.read(shoppingListServiceProvider);
    return await service.generateShoppingList(mealPlan: mealPlan);
  }

  /// Régénère la liste de courses
  Future<void> regenerate() async {
    state = const AsyncValue.loading();
    
    state = await AsyncValue.guard(() async {
      final mealPlan = await ref.read(currentMealPlanProvider.future);
      
      if (mealPlan == null) {
        return [];
      }
      
      final service = ref.read(shoppingListServiceProvider);
      return await service.generateShoppingList(mealPlan: mealPlan);
    });
  }

  /// Coche/décoche un article
  void toggleItem(int index) {
    final currentList = state.value;
    if (currentList == null || index >= currentList.length) return;
    
    final updatedList = List<ShoppingItem>.from(currentList);
    updatedList[index] = updatedList[index].copyWith(
      checked: !updatedList[index].checked,
    );
    
    state = AsyncValue.data(updatedList);
  }

  /// Coche tous les articles
  void checkAll() {
    final currentList = state.value;
    if (currentList == null) return;
    
    final updatedList = currentList
        .map((item) => item.copyWith(checked: true))
        .toList();
    
    state = AsyncValue.data(updatedList);
  }

  /// Décoche tous les articles
  void uncheckAll() {
    final currentList = state.value;
    if (currentList == null) return;
    
    final updatedList = currentList
        .map((item) => item.copyWith(checked: false))
        .toList();
    
    state = AsyncValue.data(updatedList);
  }

  /// Supprime un article
  void removeItem(int index) {
    final currentList = state.value;
    if (currentList == null || index >= currentList.length) return;
    
    final updatedList = List<ShoppingItem>.from(currentList);
    updatedList.removeAt(index);
    
    state = AsyncValue.data(updatedList);
  }

  /// Efface la liste
  void clear() {
    state = const AsyncValue.data([]);
  }
}

/// Provider pour obtenir les articles par catégorie
@riverpod
Map<String, List<ShoppingItem>> shoppingItemsByCategory(
  ShoppingItemsByCategoryRef ref,
) {
  final shoppingListAsync = ref.watch(currentShoppingListProvider);
  
  return shoppingListAsync.when(
    data: (items) {
      final grouped = <String, List<ShoppingItem>>{};
      for (final item in items) {
        grouped.putIfAbsent(item.category, () => []).add(item);
      }
      return grouped;
    },
    loading: () => {},
    error: (_, __) => {},
  );
}

/// Provider pour le nombre total d'articles
@riverpod
int totalItems(TotalItemsRef ref) {
  final shoppingListAsync = ref.watch(currentShoppingListProvider);
  
  return shoppingListAsync.when(
    data: (items) {
      final service = ref.read(shoppingListServiceProvider);
      return service.getTotalItems(items);
    },
    loading: () => 0,
    error: (_, __) => 0,
  );
}

/// Provider pour le nombre d'articles cochés
@riverpod
int checkedItems(CheckedItemsRef ref) {
  final shoppingListAsync = ref.watch(currentShoppingListProvider);
  
  return shoppingListAsync.when(
    data: (items) {
      final service = ref.read(shoppingListServiceProvider);
      return service.getCheckedItems(items);
    },
    loading: () => 0,
    error: (_, __) => 0,
  );
}

/// Provider pour le pourcentage de progression
@riverpod
double shoppingProgress(ShoppingProgressRef ref) {
  final shoppingListAsync = ref.watch(currentShoppingListProvider);
  
  return shoppingListAsync.when(
    data: (items) {
      final service = ref.read(shoppingListServiceProvider);
      return service.getProgress(items);
    },
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
}

/// Provider pour formater la liste pour partage
@riverpod
String shoppingListForSharing(ShoppingListForSharingRef ref) {
  final shoppingListAsync = ref.watch(currentShoppingListProvider);
  
  return shoppingListAsync.when(
    data: (items) {
      final service = ref.read(shoppingListServiceProvider);
      return service.formatForSharing(items);
    },
    loading: () => 'Chargement...',
    error: (_, __) => 'Erreur lors du chargement de la liste',
  );
}
