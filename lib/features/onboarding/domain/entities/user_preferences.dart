class UserPreferences {
  final int householdSize;
  final String diet;
  final String budget;
  final List<String> excludedIngredients;
  final String subscriptionStatus;

  const UserPreferences({
    required this.householdSize,
    required this.diet,
    required this.budget,
    this.excludedIngredients = const [],
    this.subscriptionStatus = 'free',
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      householdSize: json['householdSize'] as int,
      diet: json['diet'] as String,
      budget: json['budget'] as String,
      excludedIngredients: json['excludedIngredients'] != null
          ? List<String>.from(json['excludedIngredients'] as List)
          : const [],
      subscriptionStatus: json['subscriptionStatus'] as String? ?? 'free',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'householdSize': householdSize,
      'diet': diet,
      'budget': budget,
      'excludedIngredients': excludedIngredients,
      'subscriptionStatus': subscriptionStatus,
    };
  }

  UserPreferences copyWith({
    int? householdSize,
    String? diet,
    String? budget,
    List<String>? excludedIngredients,
    String? subscriptionStatus,
  }) {
    return UserPreferences(
      householdSize: householdSize ?? this.householdSize,
      diet: diet ?? this.diet,
      budget: budget ?? this.budget,
      excludedIngredients: excludedIngredients ?? this.excludedIngredients,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserPreferences &&
        other.householdSize == householdSize &&
        other.diet == diet &&
        other.budget == budget;
  }

  @override
  int get hashCode => Object.hash(householdSize, diet, budget);

  @override
  String toString() =>
      'UserPreferences(householdSize: $householdSize, diet: $diet, budget: $budget)';
}
