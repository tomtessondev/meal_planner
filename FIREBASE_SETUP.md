# 🔥 Firebase Setup Guide - MealPlanner

## Vue d'Ensemble

Ce guide explique comment configurer Firebase pour l'application MealPlanner.

---

## 📋 Prérequis

1. Compte Google
2. Projet Flutter configuré
3. Flutter CLI installé
4. Firebase CLI installé

---

## 🚀 Étape 1: Créer un Projet Firebase

### 1.1 Console Firebase
1. Aller sur [Firebase Console](https://console.firebase.google.com)
2. Cliquer sur "Ajouter un projet"
3. Nom du projet: **MealPlanner**
4. Activer Google Analytics (recommandé)
5. Créer le projet

### 1.2 Ajouter les Applications

#### Android
1. Dans la console Firebase, cliquer sur l'icône Android
2. Package name: `com.mealplanner.app` (ou votre package)
3. Télécharger `google-services.json`
4. Placer dans `android/app/`

#### iOS
1. Cliquer sur l'icône iOS
2. Bundle ID: `com.mealplanner.app` (ou votre bundle)
3. Télécharger `GoogleService-Info.plist`
4. Placer dans `ios/Runner/`

---

## 🔧 Étape 2: Installation Firebase CLI

```bash
# Installer Firebase CLI
npm install -g firebase-tools

# Se connecter
firebase login

# Installer FlutterFire CLI
dart pub global activate flutterfire_cli
```

---

## ⚙️ Étape 3: Configuration FlutterFire

```bash
# Dans le dossier meal_planner
cd meal_planner

# Configurer Firebase
flutterfire configure

# Sélectionner le projet MealPlanner
# Sélectionner les plateformes (Android, iOS)
```

Cela créera automatiquement:
- `lib/firebase_options.dart`
- Configuration pour Android et iOS

---

## 📦 Étape 4: Ajouter les Dépendances

Ajouter dans `pubspec.yaml`:

```yaml
dependencies:
  # Firebase Core
  firebase_core: ^2.24.0
  
  # Firebase Auth
  firebase_auth: ^4.15.0
  
  # Cloud Firestore
  cloud_firestore: ^4.13.0
  
  # Firebase Analytics
  firebase_analytics: ^10.7.0
  
  # Firebase Crashlytics
  firebase_crashlytics: ^3.4.0
  
  # Firebase Storage (pour images)
  firebase_storage: ^11.5.0
```

Puis:
```bash
flutter pub get
```

---

## 🔐 Étape 5: Activer les Services Firebase

### 5.1 Authentication
1. Dans Firebase Console → Authentication
2. Cliquer sur "Commencer"
3. Activer les méthodes:
   - ✅ Email/Password
   - ✅ Google (optionnel)
   - ✅ Apple (optionnel pour iOS)

### 5.2 Cloud Firestore
1. Dans Firebase Console → Firestore Database
2. Cliquer sur "Créer une base de données"
3. Mode: **Production** (avec règles de sécurité)
4. Emplacement: Choisir le plus proche (ex: europe-west1)

### 5.3 Firebase Storage
1. Dans Firebase Console → Storage
2. Cliquer sur "Commencer"
3. Mode: **Production**
4. Emplacement: Même que Firestore

### 5.4 Analytics
1. Dans Firebase Console → Analytics
2. Déjà activé si choisi lors de la création

### 5.5 Crashlytics
1. Dans Firebase Console → Crashlytics
2. Cliquer sur "Activer Crashlytics"

---

## 📝 Étape 6: Règles de Sécurité Firestore

Dans Firebase Console → Firestore → Règles:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }
    
    // Users collection
    match /users/{userId} {
      allow read: if isOwner(userId);
      allow write: if isOwner(userId);
      
      // User preferences
      match /preferences/{document=**} {
        allow read, write: if isOwner(userId);
      }
    }
    
    // Meal plans collection
    match /meal_plans/{planId} {
      allow read: if isAuthenticated() && 
                     resource.data.userId == request.auth.uid;
      allow create: if isAuthenticated() && 
                       request.resource.data.userId == request.auth.uid;
      allow update, delete: if isAuthenticated() && 
                               resource.data.userId == request.auth.uid;
    }
    
    // Shopping lists collection
    match /shopping_lists/{listId} {
      allow read: if isAuthenticated() && 
                     resource.data.userId == request.auth.uid;
      allow create: if isAuthenticated() && 
                       request.resource.data.userId == request.auth.uid;
      allow update, delete: if isAuthenticated() && 
                               resource.data.userId == request.auth.uid;
    }
    
    // Recipes collection (public read, authenticated write)
    match /recipes/{recipeId} {
      allow read: if true;
      allow create: if isAuthenticated();
      allow update, delete: if isAuthenticated() && 
                               resource.data.userId == request.auth.uid;
    }
  }
}
```

---

## 🗄️ Étape 7: Structure Firestore

### Collections

#### users/{userId}
```json
{
  "email": "user@example.com",
  "displayName": "John Doe",
  "createdAt": "2025-11-19T10:00:00Z",
  "preferences": {
    "diet": "omnivore",
    "householdSize": 4,
    "budget": "moyen"
  }
}
```

#### meal_plans/{planId}
```json
{
  "userId": "user123",
  "weekId": "2025_W47",
  "createdAt": "2025-11-19T10:00:00Z",
  "meals": {
    "monday_dinner": "recipe_id_1",
    "tuesday_dinner": "recipe_id_2",
    ...
  },
  "recipes": [
    {
      "id": "recipe_id_1",
      "name": "Poulet Rôti",
      "prepTime": 30,
      ...
    }
  ]
}
```

#### shopping_lists/{listId}
```json
{
  "userId": "user123",
  "mealPlanId": "plan_id",
  "createdAt": "2025-11-19T10:00:00Z",
  "items": [
    {
      "name": "Poulet",
      "quantity": 1.0,
      "unit": "kg",
      "category": "Viandes & Poissons",
      "checked": false
    }
  ]
}
```

---

## 🔒 Étape 8: Règles Storage

Dans Firebase Console → Storage → Règles:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Recipe images
    match /recipes/{recipeId}/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    // User profile images
    match /users/{userId}/profile/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null && 
                     request.auth.uid == userId;
    }
  }
}
```

---

## 🧪 Étape 9: Tester la Configuration

Créer un fichier de test `lib/firebase_test.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

Future<void> testFirebase() async {
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  print('✅ Firebase initialized');
  
  // Test Auth
  final auth = FirebaseAuth.instance;
  print('✅ Firebase Auth ready');
  
  // Test Firestore
  final firestore = FirebaseFirestore.instance;
  print('✅ Firestore ready');
  
  print('🎉 Firebase configuration successful!');
}
```

---

## 📱 Étape 10: Configuration Android

### android/app/build.gradle

Ajouter en bas du fichier:
```gradle
apply plugin: 'com.google.gms.google-services'
```

### android/build.gradle

Dans `dependencies`:
```gradle
classpath 'com.google.gms:google-services:4.4.0'
```

---

## 🍎 Étape 11: Configuration iOS

### ios/Podfile

Décommenter:
```ruby
platform :ios, '12.0'
```

Puis:
```bash
cd ios
pod install
cd ..
```

---

## ✅ Vérification Finale

```bash
# Nettoyer
flutter clean

# Récupérer les dépendances
flutter pub get

# Lancer l'app
flutter run
```

---

## 🐛 Dépannage

### Erreur: "No Firebase App"
- Vérifier que `Firebase.initializeApp()` est appelé dans `main()`
- Vérifier `firebase_options.dart` existe

### Erreur: "google-services.json not found"
- Vérifier le fichier dans `android/app/`
- Rebuild le projet

### Erreur iOS: "GoogleService-Info.plist not found"
- Vérifier le fichier dans `ios/Runner/`
- Ouvrir Xcode et vérifier qu'il est dans le projet

---

## 📚 Ressources

- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev)
- [Firebase Console](https://console.firebase.google.com)

---

**Configuration Firebase complète !** 🎉
