import 'package:material_ui/material_ui.dart';

enum PantryCategory {
  produce('Produce', Icons.eco_outlined),
  dairy('Dairy & Eggs', Icons.egg_outlined),
  grains('Grains & Pasta', Icons.rice_bowl_outlined),
  protein('Protein', Icons.set_meal_outlined),
  spices('Spices & Oils', Icons.local_fire_department_outlined),
  beverages('Beverages', Icons.local_cafe_outlined),
  snacks('Snacks', Icons.cookie_outlined),
  other('Other', Icons.kitchen_outlined);

  const PantryCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum StorageLocation {
  pantryShelf('Pantry Shelf', Icons.shelves),
  fridge('Fridge', Icons.kitchen),
  freezer('Freezer', Icons.ac_unit);

  const StorageLocation(this.label, this.icon);
  final String label;
  final IconData icon;
}

class PantryItem {
  const PantryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    this.minThreshold = 1,
    this.location = StorageLocation.pantryShelf,
    this.expiryDate,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final PantryCategory category;
  final double quantity;
  final String unit;
  final double minThreshold;
  final StorageLocation location;
  final DateTime? expiryDate;
  final DateTime updatedAt;

  bool get isOutOfStock => quantity <= 0;
  bool get isLowStock => quantity > 0 && quantity <= minThreshold;

  bool get isExpired {
    if (expiryDate == null) return false;
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    return expiryDate!.isBefore(startOfToday);
  }

  bool get isExpiringSoon {
    if (expiryDate == null || isExpired) return false;
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    return expiryDate!.difference(startOfToday).inDays <= 3;
  }

  PantryItem copyWith({
    String? id,
    String? name,
    PantryCategory? category,
    double? quantity,
    String? unit,
    double? minThreshold,
    StorageLocation? location,
    DateTime? expiryDate,
    bool clearExpiry = false,
    DateTime? updatedAt,
  }) {
    return PantryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      minThreshold: minThreshold ?? this.minThreshold,
      location: location ?? this.location,
      expiryDate: clearExpiry ? null : (expiryDate ?? this.expiryDate),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'quantity': quantity,
      'unit': unit,
      'minThreshold': minThreshold,
      'location': location.name,
      'expiryDate': expiryDate?.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory PantryItem.fromJson(Map<String, dynamic> json) {
    return PantryItem(
      id: json['id'] as String,
      name: json['name'] as String,
      category: PantryCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => PantryCategory.other,
      ),
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
      minThreshold: (json['minThreshold'] as num?)?.toDouble() ?? 1.0,
      location: StorageLocation.values.firstWhere(
        (l) => l.name == json['location'],
        orElse: () => StorageLocation.pantryShelf,
      ),
      expiryDate: json['expiryDate'] != null
          ? DateTime.tryParse(json['expiryDate'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }
}
