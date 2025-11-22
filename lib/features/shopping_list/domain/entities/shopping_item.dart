class ShoppingItem {
  final String name;
  final double quantity;
  final String unit;
  final String category;
  final bool checked;

  const ShoppingItem({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.category,
    this.checked = false,
  });

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(
      name: json['name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
      category: json['category'] as String,
      checked: json['checked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'category': category,
      'checked': checked,
    };
  }

  ShoppingItem copyWith({
    String? name,
    double? quantity,
    String? unit,
    String? category,
    bool? checked,
  }) {
    return ShoppingItem(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      category: category ?? this.category,
      checked: checked ?? this.checked,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShoppingItem &&
        other.name == name &&
        other.category == category;
  }

  @override
  int get hashCode => Object.hash(name, category);

  @override
  String toString() => 'ShoppingItem(name: $name, quantity: $quantity $unit)';
}
