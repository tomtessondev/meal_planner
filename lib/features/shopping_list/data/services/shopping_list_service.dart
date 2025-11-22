import '../../../recipes/domain/entities/recipe.dart';
import '../../../recipes/domain/entities/ingredient.dart';
import '../../../meal_planning/domain/entities/meal_plan.dart';
import '../../domain/entities/shopping_item.dart';

/// Service de génération de liste de courses
/// Agrège les ingrédients de toutes les recettes du planning
class ShoppingListService {
  /// Génère une liste de courses à partir d'un planning
  Future<List<ShoppingItem>> generateShoppingList({
    required MealPlan mealPlan,
  }) async {
    print('🛒 Génération de la liste de courses...');
    
    // 1. Agréger tous les ingrédients
    final Map<String, ShoppingItem> aggregated = {};
    
    for (final recipe in mealPlan.recipes) {
      for (final ingredient in recipe.ingredients) {
        final key = _normalizeIngredientName(ingredient.name);
        
        if (aggregated.containsKey(key)) {
          // Additionner les quantités si même ingrédient
          final existing = aggregated[key]!;
          aggregated[key] = existing.copyWith(
            quantity: existing.quantity + ingredient.quantity,
          );
        } else {
          // Nouveau ingrédient
          aggregated[key] = ShoppingItem(
            name: ingredient.name,
            quantity: ingredient.quantity,
            unit: ingredient.unit,
            category: _categorizeIngredient(ingredient.name),
            checked: false,
          );
        }
      }
    }
    
    // 2. Convertir en liste et trier par catégorie
    final items = aggregated.values.toList();
    items.sort((a, b) {
      final categoryCompare = a.category.compareTo(b.category);
      if (categoryCompare != 0) return categoryCompare;
      return a.name.compareTo(b.name);
    });
    
    print('✅ Liste de courses générée avec ${items.length} articles');
    return items;
  }

  /// Normalise le nom d'un ingrédient pour l'agrégation
  /// (minuscules, sans accents, singulier)
  String _normalizeIngredientName(String name) {
    return name
        .toLowerCase()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('à', 'a')
        .replaceAll('â', 'a')
        .replaceAll('ô', 'o')
        .replaceAll('û', 'u')
        .replaceAll('ù', 'u')
        .replaceAll('ç', 'c')
        .replaceAll('î', 'i')
        .replaceAll('ï', 'i')
        .trim();
  }

  /// Catégorise un ingrédient par type
  String _categorizeIngredient(String name) {
    final lower = name.toLowerCase();
    
    // Fruits & Légumes
    if (_containsAny(lower, [
      'tomate', 'laitue', 'salade', 'carotte', 'pomme', 'banane', 
      'citron', 'oignon', 'poivron', 'courgette', 'aubergine',
      'concombre', 'avocat', 'épinard', 'brocoli', 'chou',
      'poireau', 'navet', 'radis', 'céleri', 'fenouil',
      'orange', 'poire', 'fraise', 'framboise', 'myrtille',
      'cerise', 'pêche', 'abricot', 'prune', 'raisin',
      'melon', 'pastèque', 'ananas', 'mangue', 'kiwi'
    ])) {
      return 'Fruits & Légumes';
    }
    
    // Viandes & Poissons
    if (_containsAny(lower, [
      'poulet', 'bœuf', 'boeuf', 'porc', 'veau', 'agneau',
      'lardon', 'jambon', 'saucisse', 'merguez', 'steak',
      'saumon', 'thon', 'cabillaud', 'dorade', 'truite',
      'crevette', 'moule', 'huître', 'calamar', 'seiche',
      'viande', 'poisson', 'volaille'
    ])) {
      return 'Viandes & Poissons';
    }
    
    // Produits Laitiers
    if (_containsAny(lower, [
      'lait', 'beurre', 'fromage', 'yaourt', 'yogourt',
      'crème', 'œuf', 'oeuf', 'mozzarella', 'parmesan',
      'emmental', 'gruyère', 'chèvre', 'roquefort',
      'mascarpone', 'ricotta', 'feta'
    ])) {
      return 'Produits Laitiers';
    }
    
    // Épicerie Salée
    if (_containsAny(lower, [
      'pâtes', 'pates', 'riz', 'farine', 'huile', 'sel',
      'poivre', 'épice', 'curry', 'paprika', 'cumin',
      'thym', 'romarin', 'basilic', 'persil', 'coriandre',
      'ail', 'échalote', 'gingembre', 'piment',
      'sauce', 'vinaigre', 'moutarde', 'ketchup',
      'bouillon', 'concentré', 'conserve', 'boîte'
    ])) {
      return 'Épicerie';
    }
    
    // Féculents & Légumineuses
    if (_containsAny(lower, [
      'pomme de terre', 'patate', 'pois chiche', 'lentille',
      'haricot', 'quinoa', 'boulgour', 'semoule', 'couscous',
      'maïs', 'polenta'
    ])) {
      return 'Féculents';
    }
    
    // Boulangerie
    if (_containsAny(lower, [
      'pain', 'baguette', 'croissant', 'brioche', 'toast',
      'tortilla', 'pita', 'naan'
    ])) {
      return 'Boulangerie';
    }
    
    // Surgelés
    if (_containsAny(lower, [
      'surgelé', 'congelé', 'glace', 'sorbet'
    ])) {
      return 'Surgelés';
    }
    
    // Boissons
    if (_containsAny(lower, [
      'eau', 'jus', 'soda', 'coca', 'limonade', 'thé', 'café',
      'vin', 'bière', 'cidre', 'sirop'
    ])) {
      return 'Boissons';
    }
    
    // Par défaut
    return 'Divers';
  }

  /// Vérifie si une chaîne contient l'un des mots de la liste
  bool _containsAny(String text, List<String> words) {
    return words.any((word) => text.contains(word));
  }

  /// Formate une liste de courses en texte pour partage
  String formatForSharing(List<ShoppingItem> items) {
    final buffer = StringBuffer();
    buffer.writeln('📋 Ma Liste de Courses\n');
    
    // Grouper par catégorie
    final grouped = <String, List<ShoppingItem>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }
    
    // Formater chaque catégorie
    for (final category in grouped.keys) {
      buffer.writeln('$category:');
      for (final item in grouped[category]!) {
        final check = item.checked ? '✓' : '○';
        buffer.writeln('  $check ${item.quantity.toStringAsFixed(0)} ${item.unit} ${item.name}');
      }
      buffer.writeln();
    }
    
    buffer.writeln('Généré par MealPlanner 🍽️');
    return buffer.toString();
  }

  /// Calcule le nombre total d'articles
  int getTotalItems(List<ShoppingItem> items) {
    return items.length;
  }

  /// Calcule le nombre d'articles cochés
  int getCheckedItems(List<ShoppingItem> items) {
    return items.where((item) => item.checked).length;
  }

  /// Calcule le pourcentage de progression
  double getProgress(List<ShoppingItem> items) {
    if (items.isEmpty) return 0.0;
    return getCheckedItems(items) / getTotalItems(items);
  }
}
