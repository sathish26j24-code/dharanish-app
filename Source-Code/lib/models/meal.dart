class MealIngredient {
  const MealIngredient({
    required this.name,
    required this.quantity,
    required this.unit,
  });

  final String name;
  final double quantity;
  final String unit;

  MealIngredient copyWith({
    String? name,
    double? quantity,
    String? unit,
  }) {
    return MealIngredient(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'unit': unit,
    };
  }

  factory MealIngredient.fromJson(Map<String, dynamic> json) {
    return MealIngredient(
      name: json['name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
    );
  }
}

class Meal {
  const Meal({
    required this.id,
    required this.name,
    this.description = '',
    this.servings = 2,
    this.prepMinutes = 20,
    required this.ingredients,
  });

  final String id;
  final String name;
  final String description;
  final int servings;
  final int prepMinutes;
  final List<MealIngredient> ingredients;

  Meal copyWith({
    String? id,
    String? name,
    String? description,
    int? servings,
    int? prepMinutes,
    List<MealIngredient>? ingredients,
  }) {
    return Meal(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      servings: servings ?? this.servings,
      prepMinutes: prepMinutes ?? this.prepMinutes,
      ingredients: ingredients ?? this.ingredients,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'servings': servings,
      'prepMinutes': prepMinutes,
      'ingredients': ingredients.map((e) => e.toJson()).toList(),
    };
  }

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['id'] as String,
      name: json['name'] as String,
      description: (json['description'] as String?) ?? '',
      servings: (json['servings'] as num?)?.toInt() ?? 2,
      prepMinutes: (json['prepMinutes'] as num?)?.toInt() ?? 20,
      ingredients: (json['ingredients'] as List<dynamic>)
          .map((e) => MealIngredient.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
