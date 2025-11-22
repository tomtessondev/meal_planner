import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user_preferences.dart';

// State notifier for managing user preferences
class UserPreferencesNotifier extends StateNotifier<UserPreferences?> {
  UserPreferencesNotifier() : super(null);

  void setPreferences(UserPreferences preferences) {
    state = preferences;
  }

  void updatePreferences({
    int? householdSize,
    String? diet,
    String? budget,
    List<String>? excludedIngredients,
    String? subscriptionStatus,
  }) {
    if (state == null) return;

    state = UserPreferences(
      householdSize: householdSize ?? state!.householdSize,
      diet: diet ?? state!.diet,
      budget: budget ?? state!.budget,
      excludedIngredients: excludedIngredients ?? state!.excludedIngredients,
      subscriptionStatus: subscriptionStatus ?? state!.subscriptionStatus,
    );
  }

  void clearPreferences() {
    state = null;
  }
}

// Provider for user preferences
final userPreferencesProvider = StateNotifierProvider<UserPreferencesNotifier, UserPreferences?>((ref) {
  return UserPreferencesNotifier();
});
