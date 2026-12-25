import 'package:material_ui/material_ui.dart';

enum MealSlot {
  breakfast('Breakfast', Icons.wb_sunny_outlined),
  lunch('Lunch', Icons.lunch_dining_outlined),
  dinner('Dinner', Icons.dinner_dining_outlined),
  snack('Snack', Icons.apple_outlined);

  const MealSlot(this.label, this.icon);
  final String label;
  final IconData icon;
}

class MealPlanEntry {
  const MealPlanEntry({
    required this.id,
    required this.dateKey,
    required this.slot,
    required this.mealId,
    this.servingsMultiplier = 1.0,
    this.isCooked = false,
  });

  /// Normalized YYYY-MM-DD key
  final String dateKey;
  final String id;
  final MealSlot slot;
  final String mealId;
  final double servingsMultiplier;
  final bool isCooked;

  static String formatDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  MealPlanEntry copyWith({
    String? id,
    String? dateKey,
    MealSlot? slot,
    String? mealId,
    double? servingsMultiplier,
    bool? isCooked,
  }) {
    return MealPlanEntry(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      slot: slot ?? this.slot,
      mealId: mealId ?? this.mealId,
      servingsMultiplier: servingsMultiplier ?? this.servingsMultiplier,
      isCooked: isCooked ?? this.isCooked,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dateKey': dateKey,
      'slot': slot.name,
      'mealId': mealId,
      'servingsMultiplier': servingsMultiplier,
      'isCooked': isCooked,
    };
  }

  factory MealPlanEntry.fromJson(Map<String, dynamic> json) {
    return MealPlanEntry(
      id: json['id'] as String,
      dateKey: json['dateKey'] as String,
      slot: MealSlot.values.firstWhere(
        (s) => s.name == json['slot'],
        orElse: () => MealSlot.dinner,
      ),
      mealId: json['mealId'] as String,
      servingsMultiplier: (json['servingsMultiplier'] as num?)?.toDouble() ?? 1.0,
      isCooked: (json['isCooked'] as bool?) ?? false,
    );
  }
}
