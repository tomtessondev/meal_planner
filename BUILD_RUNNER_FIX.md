# Guide de Résolution - Build Runner

## Problème Actuel

Conflit de versions entre les packages de code generation:
- `analyzer` 5.13.0 vs versions plus récentes
- `build_resolvers` 2.4.2 vs versions plus récentes
- `dart_style` incompatibilités

## Solutions Testées

### ✅ Solution Actuelle (Temporaire)
```yaml
dependency_overrides:
  analyzer: 5.13.0
  build_resolvers: 2.4.2
```

### 🔄 Solutions Alternatives

#### Option 1: Utiliser Riverpod sans Code Generation
Au lieu d'utiliser `riverpod_annotation` et `riverpod_generator`, utiliser directement `flutter_riverpod`:

```dart
// Au lieu de:
@riverpod
class CurrentMealPlan extends _$CurrentMealPlan { ... }

// Utiliser:
final currentMealPlanProvider = StateNotifierProvider<MealPlanNotifier, AsyncValue<MealPlan?>>((ref) {
  return MealPlanNotifier(ref);
});
```

#### Option 2: Attendre les Mises à Jour
Les packages seront mis à jour pour être compatibles. Vérifier régulièrement:
```bash
flutter pub outdated
flutter pub upgrade
```

#### Option 3: Downgrade Flutter SDK
Si nécessaire, utiliser une version plus ancienne de Flutter:
```bash
flutter downgrade
```

## Commandes à Réessayer

### 1. Nettoyer le Cache
```bash
cd meal_planner
flutter clean
flutter pub get
```

### 2. Générer le Code
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 3. En cas d'échec, Watch Mode
```bash
dart run build_runner watch --delete-conflicting-outputs
```

## Workaround Immédiat

Pour continuer le développement sans attendre la résolution:

1. **Commenter les imports `.g.dart`** temporairement
2. **Utiliser les services directement** sans providers générés
3. **Créer des providers manuels** si nécessaire

### Exemple de Provider Manuel

```dart
// Au lieu de provider généré
final mealPlannerServiceProvider = Provider<MealPlannerService>((ref) {
  final aiGenerator = ref.watch(recipeGeneratorProvider);
  return MealPlannerService(aiGenerator: aiGenerator);
});

final currentMealPlanProvider = StateNotifierProvider<MealPlanNotifier, AsyncValue<MealPlan?>>((ref) {
  return MealPlanNotifier(ref);
});

class MealPlanNotifier extends StateNotifier<AsyncValue<MealPlan?>> {
  final Ref ref;
  
  MealPlanNotifier(this.ref) : super(const AsyncValue.data(null));
  
  Future<void> generateWeeklyPlan() async {
    final preferences = ref.read(userPreferencesProvider);
    if (preferences == null) return;
    
    state = const AsyncValue.loading();
    
    try {
      final service = ref.read(mealPlannerServiceProvider);
      final plan = await service.generateWeeklyPlan(
        userId: 'current_user',
        preferences: preferences,
      );
      state = AsyncValue.data(plan);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
```

## Vérification de la Résolution

Une fois le problème résolu, vérifier:

```bash
# 1. Vérifier que les fichiers .g.dart sont générés
ls lib/**/*.g.dart

# 2. Vérifier qu'il n'y a pas d'erreurs
flutter analyze

# 3. Tester l'application
flutter run
```

## Ressources

- [Riverpod Documentation](https://riverpod.dev)
- [Build Runner Issues](https://github.com/dart-lang/build/issues)
- [Flutter Issues](https://github.com/flutter/flutter/issues)

## Notes

- Ce problème est temporaire et sera résolu avec les mises à jour des packages
- L'application fonctionne sans les fichiers `.g.dart` en utilisant des providers manuels
- Les services (MealPlannerService, ShoppingListService) sont complètement fonctionnels
