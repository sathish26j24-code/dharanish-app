class UnitUtils {
  static const List<String> commonUnits = [
    'pcs',
    'g',
    'kg',
    'ml',
    'L',
    'cups',
    'tbsp',
    'tsp',
    'pack',
    'can',
    'bottle',
    'bunch',
  ];

  static String normalizeName(String name) {
    return name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  static String formatQty(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    final fixed = value.toStringAsFixed(2);
    return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static String _canonicalUnit(String unit) {
    final u = unit.trim().toLowerCase();
    switch (u) {
      case 'pc':
      case 'piece':
      case 'pieces':
      case 'pcs':
        return 'pcs';
      case 'gram':
      case 'grams':
      case 'g':
        return 'g';
      case 'kilogram':
      case 'kilograms':
      case 'kg':
        return 'kg';
      case 'milliliter':
      case 'milliliters':
      case 'ml':
        return 'ml';
      case 'liter':
      case 'liters':
      case 'l':
        return 'L';
      case 'cup':
      case 'cups':
        return 'cups';
      case 'tbsp':
      case 'tablespoon':
      case 'tablespoons':
        return 'tbsp';
      case 'tsp':
      case 'teaspoon':
      case 'teaspoons':
        return 'tsp';
      case 'packs':
      case 'pack':
        return 'pack';
      case 'cans':
      case 'can':
        return 'can';
      case 'bottles':
      case 'bottle':
        return 'bottle';
      case 'bunches':
      case 'bunch':
        return 'bunch';
      default:
        return unit.trim();
    }
  }

  static const Map<String, double> _weightInGrams = {
    'g': 1.0,
    'kg': 1000.0,
  };

  static const Map<String, double> _volumeInMl = {
    'ml': 1.0,
    'L': 1000.0,
    'cups': 240.0,
    'tbsp': 15.0,
    'tsp': 5.0,
  };

  /// Converts [qty] from [fromUnit] into [toUnit] if they belong to the same
  /// measurement family (weight, volume, or identical discrete unit).
  /// Returns null when units are incompatible.
  static double? convert(double qty, String fromUnit, String toUnit) {
    final from = _canonicalUnit(fromUnit);
    final to = _canonicalUnit(toUnit);
    if (from == to) return qty;

    if (_weightInGrams.containsKey(from) && _weightInGrams.containsKey(to)) {
      final grams = qty * _weightInGrams[from]!;
      return grams / _weightInGrams[to]!;
    }

    if (_volumeInMl.containsKey(from) && _volumeInMl.containsKey(to)) {
      final ml = qty * _volumeInMl[from]!;
      return ml / _volumeInMl[to]!;
    }

    return null;
  }
}
