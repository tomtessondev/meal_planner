# Configuration de l'IA (Claude API)

## 🤖 Génération de Recettes avec Claude

L'application utilise l'API Claude d'Anthropic pour générer des recettes personnalisées basées sur les préférences de l'utilisateur.

## 📋 Prérequis

1. **Compte Anthropic** : Créez un compte sur [console.anthropic.com](https://console.anthropic.com)
2. **Clé API** : Générez une clé API dans votre console Anthropic
3. **Crédits** : Assurez-vous d'avoir des crédits disponibles (5$ gratuits à l'inscription)

## 🔑 Configuration

### 1. Obtenir une Clé API

1. Allez sur [console.anthropic.com](https://console.anthropic.com)
2. Connectez-vous ou créez un compte
3. Naviguez vers "API Keys"
4. Cliquez sur "Create Key"
5. Copiez votre clé API (elle commence par `sk-ant-`)

### 2. Configurer le Fichier .env

1. Ouvrez le fichier `.env` dans le dossier `meal_planner/`
2. Ajoutez votre clé API :

```env
ANTHROPIC_API_KEY=sk-ant-api03-votre-clé-ici
```

3. Sauvegardez le fichier

### 3. Vérifier la Configuration

Le fichier `.env` doit ressembler à ceci :

```env
# Anthropic API (Claude)
ANTHROPIC_API_KEY=sk-ant-api03-xxxxxxxxxxxxxxxxxxxxx

# RevenueCat (Monétisation) - Optionnel pour le moment
# REVENUECAT_PUBLIC_KEY=votre_clé_revenuecat
```

## 🚀 Utilisation

### Service AIRecipeGenerator

Le service `AIRecipeGenerator` est utilisé pour générer des recettes :

```dart
import 'package:meal_planner/features/recipes/data/services/ai_recipe_generator.dart';
import 'package:meal_planner/features/onboarding/domain/entities/user_preferences.dart';

// Créer une instance du générateur
final generator = AIRecipeGenerator();

// Créer les préférences utilisateur
final preferences = UserPreferences(
  householdSize: 2,
  diet: 'omnivore',
  budget: 'moyen',
);

// Générer une recette
try {
  final recipe = await generator.generateRecipe(preferences);
  print('Recette générée : ${recipe.name}');
} catch (e) {
  print('Erreur : $e');
}
```

### Générer Plusieurs Recettes

```dart
// Générer 5 recettes pour un planning hebdomadaire
final recipes = await generator.generateMultipleRecipes(preferences, 5);
print('${recipes.length} recettes générées');
```

## 📊 Coûts et Limites

### Tarification Claude API

- **Claude 3.5 Sonnet** (modèle utilisé) :
  - Input : $3 / million de tokens
  - Output : $15 / million de tokens
  
### Estimation par Recette

- **Tokens par recette** : ~1000 tokens (input + output)
- **Coût par recette** : ~$0.015 (1.5 centimes)
- **100 recettes** : ~$1.50
- **1000 recettes** : ~$15

### Crédits Gratuits

- **5$ offerts** à l'inscription = ~330 recettes gratuites

### Optimisations

Le service inclut des optimisations :
- Délai de 500ms entre chaque génération (évite rate limiting)
- Gestion d'erreurs robuste
- Parsing flexible du JSON (avec ou sans markdown)

## 🔧 Dépannage

### Erreur : "ANTHROPIC_API_KEY not found"

**Solution :**
1. Vérifiez que le fichier `.env` existe dans `meal_planner/`
2. Vérifiez que la clé commence par `ANTHROPIC_API_KEY=`
3. Redémarrez l'application

### Erreur : "Failed to generate recipe: 401"

**Solution :**
- Votre clé API est invalide ou expirée
- Générez une nouvelle clé dans la console Anthropic

### Erreur : "Failed to generate recipe: 429"

**Solution :**
- Vous avez dépassé la limite de requêtes
- Attendez quelques secondes avant de réessayer
- Le service inclut déjà un délai de 500ms entre les requêtes

### Erreur : "Failed to generate recipe: 500"

**Solution :**
- Erreur temporaire de l'API Anthropic
- Réessayez dans quelques instants

## 📝 Format de Réponse

Claude génère des recettes au format JSON :

```json
{
  "name": "Poulet rôti aux légumes",
  "description": "Un plat savoureux et équilibré",
  "prepTime": 30,
  "cookTime": 20,
  "servings": 2,
  "difficulty": "Facile",
  "category": "Plat principal",
  "cuisine": "Française",
  "ingredients": [
    {
      "name": "Poulet",
      "quantity": 400,
      "unit": "g"
    }
  ],
  "steps": [
    "Préchauffer le four à 180°C",
    "Assaisonner le poulet"
  ],
  "nutrition": {
    "calories": 450,
    "protein": 35,
    "carbs": 25,
    "fat": 20
  },
  "tags": ["rapide", "équilibré"]
}
```

## 🎯 Personnalisation

### Modifier le Prompt

Pour personnaliser les recettes générées, modifiez la méthode `_buildPrompt()` dans :
`lib/features/recipes/data/services/ai_recipe_generator.dart`

### Changer le Modèle

Pour utiliser un autre modèle Claude :

```dart
'model': 'claude-3-5-sonnet-20241022', // Actuel
// ou
'model': 'claude-3-opus-20240229',     // Plus puissant mais plus cher
// ou
'model': 'claude-3-haiku-20240307',    // Plus rapide et moins cher
```

## 📚 Ressources

- [Documentation Claude API](https://docs.anthropic.com/claude/reference/getting-started-with-the-api)
- [Console Anthropic](https://console.anthropic.com)
- [Tarification](https://www.anthropic.com/pricing)
- [Limites de taux](https://docs.anthropic.com/claude/reference/rate-limits)

## ⚠️ Sécurité

**IMPORTANT :**
- Ne commitez JAMAIS votre clé API dans Git
- Le fichier `.env` est dans `.gitignore`
- Ne partagez jamais votre clé API publiquement
- Régénérez votre clé si elle est compromise

## 🔄 Prochaines Étapes

1. ✅ Service de génération IA créé
2. ⏳ Intégrer dans le HomeScreen
3. ⏳ Ajouter un cache local des recettes
4. ⏳ Implémenter la génération d'images (DALL-E ou Unsplash)
5. ⏳ Ajouter des filtres avancés (allergies, ingrédients exclus)
