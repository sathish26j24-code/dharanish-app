import 'package:material_ui/material_ui.dart';

import '../data/seed_data.dart';
import '../models/meal.dart';
import '../models/meal_plan_entry.dart';
import '../models/pantry_item.dart';
import '../models/shopping_item.dart';
import '../services/pantry_storage.dart';
import '../utils/unit_utils.dart';

class _AggregatedNeed {
  _AggregatedNeed({
    required this.displayName,
    required this.unit,
    required this.neededQty,
    required this.mealNames,
  });

  final String displayName;
  final String unit;
  double neededQty;
  final Set<String> mealNames;
}

class PantryController extends ChangeNotifier {
  PantryController({PantryStorage? storage})
      : _storage = storage ?? PantryStorage();

  final PantryStorage _storage;

  bool _isLoading = true;
  ThemeMode _themeMode = ThemeMode.system;
  List<PantryItem> _pantryItems = [];
  List<Meal> _meals = [];
  List<MealPlanEntry> _mealPlan = [];
  List<ShoppingItem> _manualShoppingItems = [];
  Set<String> _checkedMissingKeys = {};

  bool get isLoading => _isLoading;
  ThemeMode get themeMode => _themeMode;
  List<PantryItem> get pantryItems => List.unmodifiable(_pantryItems);
  List<Meal> get meals => List.unmodifiable(_meals);
  List<MealPlanEntry> get mealPlan => List.unmodifiable(_mealPlan);
  List<ShoppingItem> get manualShoppingItems =>
      List.unmodifiable(_manualShoppingItems);

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    final initialized = await _storage.isInitialized();
    _themeMode = await _storage.loadThemeMode();

    if (!initialized) {
      _pantryItems = SeedData.initialPantry();
      _meals = SeedData.initialMeals();
      _mealPlan = SeedData.initialMealPlan();
      _manualShoppingItems = SeedData.initialShoppingItems();
      _checkedMissingKeys = {};
      await _persistAll();
      await _storage.markInitialized();
    } else {
      _pantryItems = await _storage.loadPantry();
      _meals = await _storage.loadMeals();
      _mealPlan = await _storage.loadMealPlan();
      _manualShoppingItems = await _storage.loadShoppingItems();
      _checkedMissingKeys = await _storage.loadCheckedMissingKeys();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> resetDemoData() async {
    _pantryItems = SeedData.initialPantry();
    _meals = SeedData.initialMeals();
    _mealPlan = SeedData.initialMealPlan();
    _manualShoppingItems = SeedData.initialShoppingItems();
    _checkedMissingKeys = {};
    await _persistAll();
    notifyListeners();
  }

  Future<void> _persistAll() async {
    await Future.wait([
      _storage.savePantry(_pantryItems),
      _storage.saveMeals(_meals),
      _storage.saveMealPlan(_mealPlan),
      _storage.saveShoppingItems(_manualShoppingItems),
      _storage.saveCheckedMissingKeys(_checkedMissingKeys),
    ]);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode);
  }

  // ---------------------------------------------------------------------------
  // Pantry Inventory & Duplicate Prevention
  // ---------------------------------------------------------------------------

  PantryItem? findPantryMatch(String name) {
    final target = UnitUtils.normalizeName(name);
    if (target.isEmpty) return null;
    for (final item in _pantryItems) {
      if (UnitUtils.normalizeName(item.name) == target) {
        return item;
      }
    }
    return null;
  }

  List<PantryItem> searchPantry(String query) {
    final q = UnitUtils.normalizeName(query);
    if (q.isEmpty) return _pantryItems;
    return _pantryItems
        .where((item) => UnitUtils.normalizeName(item.name).contains(q))
        .toList();
  }

  List<PantryItem> get lowOrOutStockItems => _pantryItems
      .where((item) => item.isLowStock || item.isOutOfStock)
      .toList();

  List<PantryItem> get expiringOrExpiredItems => _pantryItems
      .where((item) => item.isExpiringSoon || item.isExpired)
      .toList();

  Future<void> upsertPantryItem(PantryItem item) async {
    final idx = _pantryItems.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      _pantryItems[idx] = item.copyWith(updatedAt: DateTime.now());
    } else {
      _pantryItems.add(item.copyWith(updatedAt: DateTime.now()));
    }
    notifyListeners();
    await _storage.savePantry(_pantryItems);
  }

  Future<void> adjustPantryQuantity(String id, double delta) async {
    final idx = _pantryItems.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    final current = _pantryItems[idx];
    final nextQty = (current.quantity + delta).clamp(0.0, 99999.0);
    _pantryItems[idx] = current.copyWith(
      quantity: double.parse(nextQty.toStringAsFixed(2)),
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _storage.savePantry(_pantryItems);
  }

  Future<void> deletePantryItem(String id) async {
    _pantryItems.removeWhere((e) => e.id == id);
    notifyListeners();
    await _storage.savePantry(_pantryItems);
  }

  // ---------------------------------------------------------------------------
  // Meals & Meal Planning
  // ---------------------------------------------------------------------------

  Meal? getMealById(String mealId) {
    for (final meal in _meals) {
      if (meal.id == mealId) return meal;
    }
    return null;
  }

  /// Returns (availableCount, totalCount) for a meal based on current pantry.
  ({int available, int total}) getMealReadiness(
    Meal meal, {
    double multiplier = 1.0,
  }) {
    int available = 0;
    for (final ing in meal.ingredients) {
      final match = findPantryMatch(ing.name);
      if (match == null) continue;
      final inPantry =
          UnitUtils.convert(match.quantity, match.unit, ing.unit) ?? 0.0;
      if (inPantry >= ing.quantity * multiplier) {
        available++;
      }
    }
    return (available: available, total: meal.ingredients.length);
  }

  Future<void> upsertMeal(Meal meal) async {
    final idx = _meals.indexWhere((m) => m.id == meal.id);
    if (idx >= 0) {
      _meals[idx] = meal;
    } else {
      _meals.add(meal);
    }
    notifyListeners();
    await _storage.saveMeals(_meals);
  }

  Future<void> deleteMeal(String mealId) async {
    _meals.removeWhere((m) => m.id == mealId);
    _mealPlan.removeWhere((e) => e.mealId == mealId);
    notifyListeners();
    await Future.wait([
      _storage.saveMeals(_meals),
      _storage.saveMealPlan(_mealPlan),
    ]);
  }

  List<MealPlanEntry> entriesForDate(String dateKey) {
    return _mealPlan.where((e) => e.dateKey == dateKey).toList()
      ..sort((a, b) => a.slot.index.compareTo(b.slot.index));
  }

  Future<void> addMealPlanEntry(MealPlanEntry entry) async {
    _mealPlan.add(entry);
    notifyListeners();
    await _storage.saveMealPlan(_mealPlan);
  }

  Future<void> removeMealPlanEntry(String entryId) async {
    _mealPlan.removeWhere((e) => e.id == entryId);
    notifyListeners();
    await _storage.saveMealPlan(_mealPlan);
  }

  /// Marks a planned meal as cooked and deducts its ingredients from the pantry.
  Future<void> toggleMealCooked(String entryId) async {
    final idx = _mealPlan.indexWhere((e) => e.id == entryId);
    if (idx < 0) return;

    final entry = _mealPlan[idx];
    final nextCooked = !entry.isCooked;
    _mealPlan[idx] = entry.copyWith(isCooked: nextCooked);

    final meal = getMealById(entry.mealId);
    if (meal != null) {
      for (final ing in meal.ingredients) {
        final matchIdx = _pantryItems.indexWhere(
          (p) =>
              UnitUtils.normalizeName(p.name) ==
              UnitUtils.normalizeName(ing.name),
        );
        if (matchIdx < 0) continue;

        final pantryItem = _pantryItems[matchIdx];
        final deltaInPantryUnit = UnitUtils.convert(
          ing.quantity * entry.servingsMultiplier,
          ing.unit,
          pantryItem.unit,
        );
        if (deltaInPantryUnit == null) continue;

        final updatedQty = nextCooked
            ? (pantryItem.quantity - deltaInPantryUnit).clamp(0.0, 99999.0)
            : (pantryItem.quantity + deltaInPantryUnit).clamp(0.0, 99999.0);

        _pantryItems[matchIdx] = pantryItem.copyWith(
          quantity: double.parse(updatedQty.toStringAsFixed(2)),
          updatedAt: DateTime.now(),
        );
      }
    }

    notifyListeners();
    await Future.wait([
      _storage.saveMealPlan(_mealPlan),
      _storage.savePantry(_pantryItems),
    ]);
  }

  // ---------------------------------------------------------------------------
  // Auto-Computed Missing Ingredients & Shopping List
  // ---------------------------------------------------------------------------

  List<MissingIngredient> get missingIngredients {
    final Map<String, _AggregatedNeed> aggregated = {};

    for (final entry in _mealPlan) {
      if (entry.isCooked) continue;
      final meal = getMealById(entry.mealId);
      if (meal == null) continue;

      for (final ing in meal.ingredients) {
        final normName = UnitUtils.normalizeName(ing.name);
        final needed = ing.quantity * entry.servingsMultiplier;

        // Try merging with an existing entry of the same name and compatible unit
        final existingKey = _findCompatibleNeedKey(
          aggregated,
          normName,
          ing.unit,
        );
        if (existingKey != null) {
          final current = aggregated[existingKey]!;
          final converted =
              UnitUtils.convert(needed, ing.unit, current.unit) ?? 0.0;
          current.neededQty += converted;
          current.mealNames.add(meal.name);
        } else {
          final key = '$normName|${ing.unit.toLowerCase()}';
          aggregated[key] = _AggregatedNeed(
            displayName: ing.name,
            unit: ing.unit,
            neededQty: needed,
            mealNames: {meal.name},
          );
        }
      }
    }

    final List<MissingIngredient> result = [];
    for (final mapEntry in aggregated.entries) {
      final key = mapEntry.key;
      final need = mapEntry.value;
      final pantryMatch = findPantryMatch(need.displayName);

      double inPantry = 0.0;
      if (pantryMatch != null) {
        inPantry = UnitUtils.convert(
              pantryMatch.quantity,
              pantryMatch.unit,
              need.unit,
            ) ??
            0.0;
      }

      final shortfall = need.neededQty - inPantry;
      if (shortfall > 0.001) {
        result.add(
          MissingIngredient(
            key: key,
            name: need.displayName,
            neededQty: double.parse(need.neededQty.toStringAsFixed(2)),
            inPantryQty: double.parse(inPantry.toStringAsFixed(2)),
            missingQty: double.parse(shortfall.toStringAsFixed(2)),
            unit: need.unit,
            mealNames: need.mealNames.toList()..sort(),
            isChecked: _checkedMissingKeys.contains(key),
          ),
        );
      }
    }

    result.sort((a, b) => a.name.compareTo(b.name));
    return result;
  }

  String? _findCompatibleNeedKey(
    Map<String, _AggregatedNeed> map,
    String normName,
    String unit,
  ) {
    for (final entry in map.entries) {
      if (!entry.key.startsWith('$normName|')) continue;
      if (UnitUtils.convert(1.0, unit, entry.value.unit) != null) {
        return entry.key;
      }
    }
    return null;
  }

  Future<void> toggleMissingIngredientChecked(String key) async {
    if (_checkedMissingKeys.contains(key)) {
      _checkedMissingKeys.remove(key);
    } else {
      _checkedMissingKeys.add(key);
    }
    notifyListeners();
    await _storage.saveCheckedMissingKeys(_checkedMissingKeys);
  }

  Future<void> addManualShoppingItem(ShoppingItem item) async {
    final normName = UnitUtils.normalizeName(item.name);
    final existingIdx = _manualShoppingItems.indexWhere(
      (s) =>
          UnitUtils.normalizeName(s.name) == normName &&
          UnitUtils.convert(1.0, item.unit, s.unit) != null,
    );

    if (existingIdx >= 0) {
      final existing = _manualShoppingItems[existingIdx];
      final added =
          UnitUtils.convert(item.quantity, item.unit, existing.unit) ??
              item.quantity;
      _manualShoppingItems[existingIdx] = existing.copyWith(
        quantity: double.parse((existing.quantity + added).toStringAsFixed(2)),
        isChecked: false,
      );
    } else {
      _manualShoppingItems.add(item);
    }
    notifyListeners();
    await _storage.saveShoppingItems(_manualShoppingItems);
  }

  Future<void> addLowStockItemToShoppingList(PantryItem pantryItem) async {
    final targetQty =
        (pantryItem.minThreshold * 2 - pantryItem.quantity).clamp(1.0, 999.0);
    await addManualShoppingItem(
      ShoppingItem(
        id: 'shop_${DateTime.now().microsecondsSinceEpoch}',
        name: pantryItem.name,
        quantity: double.parse(targetQty.toStringAsFixed(2)),
        unit: pantryItem.unit,
        source: ShoppingSource.lowStock,
        note: 'Low stock restock',
      ),
    );
  }

  Future<void> toggleManualShoppingItem(String id) async {
    final idx = _manualShoppingItems.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    _manualShoppingItems[idx] = _manualShoppingItems[idx].copyWith(
      isChecked: !_manualShoppingItems[idx].isChecked,
    );
    notifyListeners();
    await _storage.saveShoppingItems(_manualShoppingItems);
  }

  Future<void> deleteManualShoppingItem(String id) async {
    _manualShoppingItems.removeWhere((e) => e.id == id);
    notifyListeners();
    await _storage.saveShoppingItems(_manualShoppingItems);
  }

  int get checkedShoppingCount {
    final checkedMissing =
        missingIngredients.where((m) => m.isChecked).length;
    final checkedManual =
        _manualShoppingItems.where((m) => m.isChecked).length;
    return checkedMissing + checkedManual;
  }

  /// Moves all checked shopping items (both meal-plan missing ingredients and
  /// manual/restock items) into the Pantry Inventory, updating quantities or
  /// creating new pantry entries.
  Future<int> restockPantryFromChecked() async {
    int restockedCount = 0;

    final currentMissing = missingIngredients;
    for (final m in currentMissing) {
      if (!m.isChecked) continue;
      await _addPurchasedToPantry(m.name, m.missingQty, m.unit);
      _checkedMissingKeys.remove(m.key);
      restockedCount++;
    }

    final remainingManual = <ShoppingItem>[];
    for (final item in _manualShoppingItems) {
      if (item.isChecked) {
        await _addPurchasedToPantry(item.name, item.quantity, item.unit);
        restockedCount++;
      } else {
        remainingManual.add(item);
      }
    }
    _manualShoppingItems = remainingManual;

    notifyListeners();
    await Future.wait([
      _storage.savePantry(_pantryItems),
      _storage.saveShoppingItems(_manualShoppingItems),
      _storage.saveCheckedMissingKeys(_checkedMissingKeys),
    ]);
    return restockedCount;
  }

  Future<void> _addPurchasedToPantry(
    String name,
    double qty,
    String unit,
  ) async {
    final norm = UnitUtils.normalizeName(name);
    final idx = _pantryItems.indexWhere(
      (p) => UnitUtils.normalizeName(p.name) == norm,
    );

    if (idx >= 0) {
      final existing = _pantryItems[idx];
      final converted = UnitUtils.convert(qty, unit, existing.unit);
      if (converted != null) {
        _pantryItems[idx] = existing.copyWith(
          quantity:
              double.parse((existing.quantity + converted).toStringAsFixed(2)),
          updatedAt: DateTime.now(),
        );
        return;
      }
    }

    _pantryItems.add(
      PantryItem(
        id: 'p_${DateTime.now().microsecondsSinceEpoch}_${_pantryItems.length}',
        name: name,
        category: PantryCategory.other,
        quantity: double.parse(qty.toStringAsFixed(2)),
        unit: unit,
        minThreshold: 1,
        location: StorageLocation.pantryShelf,
        updatedAt: DateTime.now(),
      ),
    );
  }
}
