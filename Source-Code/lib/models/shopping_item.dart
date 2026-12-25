enum ShoppingSource { manual, lowStock }

class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    this.isChecked = false,
    this.source = ShoppingSource.manual,
    this.note = '',
  });

  final String id;
  final String name;
  final double quantity;
  final String unit;
  final bool isChecked;
  final ShoppingSource source;
  final String note;

  ShoppingItem copyWith({
    String? id,
    String? name,
    double? quantity,
    String? unit,
    bool? isChecked,
    ShoppingSource? source,
    String? note,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      isChecked: isChecked ?? this.isChecked,
      source: source ?? this.source,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'isChecked': isChecked,
      'source': source.name,
      'note': note,
    };
  }

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(
      id: json['id'] as String,
      name: json['name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
      isChecked: (json['isChecked'] as bool?) ?? false,
      source: ShoppingSource.values.firstWhere(
        (s) => s.name == json['source'],
        orElse: () => ShoppingSource.manual,
      ),
      note: (json['note'] as String?) ?? '',
    );
  }
}

class MissingIngredient {
  const MissingIngredient({
    required this.key,
    required this.name,
    required this.neededQty,
    required this.inPantryQty,
    required this.missingQty,
    required this.unit,
    required this.mealNames,
    required this.isChecked,
  });

  final String key;
  final String name;
  final double neededQty;
  final double inPantryQty;
  final double missingQty;
  final String unit;
  final List<String> mealNames;
  final bool isChecked;
}
