import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for Firestore instance
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

/// Firestore Service for database operations
class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService(this._firestore);

  // ==================== USERS ====================

  /// Get user document reference
  DocumentReference<Map<String, dynamic>> userDoc(String userId) {
    return _firestore.collection('users').doc(userId);
  }

  /// Create or update user profile
  Future<void> setUserProfile({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    await userDoc(userId).set(data, SetOptions(merge: true));
  }

  /// Get user profile
  Future<DocumentSnapshot<Map<String, dynamic>>> getUserProfile(
    String userId,
  ) async {
    return await userDoc(userId).get();
  }

  /// Stream user profile
  Stream<DocumentSnapshot<Map<String, dynamic>>> streamUserProfile(
    String userId,
  ) {
    return userDoc(userId).snapshots();
  }

  /// Update user preferences
  Future<void> updateUserPreferences({
    required String userId,
    required Map<String, dynamic> preferences,
  }) async {
    await userDoc(userId).update({'preferences': preferences});
  }

  // ==================== MEAL PLANS ====================

  /// Get meal plans collection reference
  CollectionReference<Map<String, dynamic>> mealPlansCollection() {
    return _firestore.collection('meal_plans');
  }

  /// Create meal plan
  Future<DocumentReference<Map<String, dynamic>>> createMealPlan({
    required Map<String, dynamic> data,
  }) async {
    return await mealPlansCollection().add(data);
  }

  /// Get meal plan by ID
  Future<DocumentSnapshot<Map<String, dynamic>>> getMealPlan(
    String planId,
  ) async {
    return await mealPlansCollection().doc(planId).get();
  }

  /// Update meal plan
  Future<void> updateMealPlan({
    required String planId,
    required Map<String, dynamic> data,
  }) async {
    await mealPlansCollection().doc(planId).update(data);
  }

  /// Delete meal plan
  Future<void> deleteMealPlan(String planId) async {
    await mealPlansCollection().doc(planId).delete();
  }

  /// Get user's meal plans
  Query<Map<String, dynamic>> getUserMealPlans(String userId) {
    return mealPlansCollection()
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true);
  }

  /// Stream user's meal plans
  Stream<QuerySnapshot<Map<String, dynamic>>> streamUserMealPlans(
    String userId,
  ) {
    return getUserMealPlans(userId).snapshots();
  }

  /// Get meal plan by week
  Future<QuerySnapshot<Map<String, dynamic>>> getMealPlanByWeek({
    required String userId,
    required String weekId,
  }) async {
    return await mealPlansCollection()
        .where('userId', isEqualTo: userId)
        .where('weekId', isEqualTo: weekId)
        .limit(1)
        .get();
  }

  // ==================== SHOPPING LISTS ====================

  /// Get shopping lists collection reference
  CollectionReference<Map<String, dynamic>> shoppingListsCollection() {
    return _firestore.collection('shopping_lists');
  }

  /// Create shopping list
  Future<DocumentReference<Map<String, dynamic>>> createShoppingList({
    required Map<String, dynamic> data,
  }) async {
    return await shoppingListsCollection().add(data);
  }

  /// Get shopping list by ID
  Future<DocumentSnapshot<Map<String, dynamic>>> getShoppingList(
    String listId,
  ) async {
    return await shoppingListsCollection().doc(listId).get();
  }

  /// Update shopping list
  Future<void> updateShoppingList({
    required String listId,
    required Map<String, dynamic> data,
  }) async {
    await shoppingListsCollection().doc(listId).update(data);
  }

  /// Delete shopping list
  Future<void> deleteShoppingList(String listId) async {
    await shoppingListsCollection().doc(listId).delete();
  }

  /// Get user's shopping lists
  Query<Map<String, dynamic>> getUserShoppingLists(String userId) {
    return shoppingListsCollection()
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true);
  }

  /// Stream user's shopping lists
  Stream<QuerySnapshot<Map<String, dynamic>>> streamUserShoppingLists(
    String userId,
  ) {
    return getUserShoppingLists(userId).snapshots();
  }

  /// Update shopping list item checked status
  Future<void> updateShoppingListItemChecked({
    required String listId,
    required int itemIndex,
    required bool checked,
  }) async {
    final doc = await getShoppingList(listId);
    final data = doc.data();
    if (data != null && data['items'] != null) {
      final items = List<Map<String, dynamic>>.from(data['items']);
      if (itemIndex < items.length) {
        items[itemIndex]['checked'] = checked;
        await updateShoppingList(listId: listId, data: {'items': items});
      }
    }
  }

  // ==================== RECIPES ====================

  /// Get recipes collection reference
  CollectionReference<Map<String, dynamic>> recipesCollection() {
    return _firestore.collection('recipes');
  }

  /// Create recipe
  Future<DocumentReference<Map<String, dynamic>>> createRecipe({
    required Map<String, dynamic> data,
  }) async {
    return await recipesCollection().add(data);
  }

  /// Get recipe by ID
  Future<DocumentSnapshot<Map<String, dynamic>>> getRecipe(
    String recipeId,
  ) async {
    return await recipesCollection().doc(recipeId).get();
  }

  /// Update recipe
  Future<void> updateRecipe({
    required String recipeId,
    required Map<String, dynamic> data,
  }) async {
    await recipesCollection().doc(recipeId).update(data);
  }

  /// Delete recipe
  Future<void> deleteRecipe(String recipeId) async {
    await recipesCollection().doc(recipeId).delete();
  }

  /// Get all recipes (public)
  Query<Map<String, dynamic>> getAllRecipes() {
    return recipesCollection().orderBy('createdAt', descending: true);
  }

  /// Stream all recipes
  Stream<QuerySnapshot<Map<String, dynamic>>> streamAllRecipes() {
    return getAllRecipes().snapshots();
  }

  /// Get user's recipes
  Query<Map<String, dynamic>> getUserRecipes(String userId) {
    return recipesCollection()
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true);
  }

  /// Stream user's recipes
  Stream<QuerySnapshot<Map<String, dynamic>>> streamUserRecipes(
    String userId,
  ) {
    return getUserRecipes(userId).snapshots();
  }

  /// Search recipes by name
  Query<Map<String, dynamic>> searchRecipesByName(String searchTerm) {
    return recipesCollection()
        .where('name', isGreaterThanOrEqualTo: searchTerm)
        .where('name', isLessThanOrEqualTo: '$searchTerm\uf8ff')
        .limit(20);
  }

  /// Get recipes by category
  Query<Map<String, dynamic>> getRecipesByCategory(String category) {
    return recipesCollection()
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true);
  }

  // ==================== BATCH OPERATIONS ====================

  /// Batch write operation
  WriteBatch batch() {
    return _firestore.batch();
  }

  /// Run transaction
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler,
  ) async {
    return await _firestore.runTransaction(transactionHandler);
  }
}

/// Provider for FirestoreService
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService(ref.watch(firestoreProvider));
});
