import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';
import '../models/meal_plan_entry.dart';
import '../models/pantry_item.dart';
import '../models/shopping_item.dart';

class PantryStorage {
  static const _kInitialized = 'pm_initialized_v1';
  static const _kPantryItems = 'pm_pantry_items_v1';
  static const _kMeals = 'pm_meals_v1';
  static const _kMealPlan = 'pm_meal_plan_v1';
  static const _kShoppingItems = 'pm_shopping_items_v1';
  static const _kCheckedMissingKeys = 'pm_checked_missing_keys_v1';
  static const _kThemeMode = 'pm_theme_mode_v1';

  Future<bool> isInitialized() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kInitialized) ?? false;
  }

  Future<void> markInitialized() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kInitialized, true);
  }

  Future<List<PantryItem>> loadPantry() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kPantryItems);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => PantryItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> savePantry(List<PantryItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kPantryItems,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<Meal>> loadMeals() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kMeals);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Meal.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveMeals(List<Meal> meals) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kMeals,
      jsonEncode(meals.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<MealPlanEntry>> loadMealPlan() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kMealPlan);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => MealPlanEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveMealPlan(List<MealPlanEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kMealPlan,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<ShoppingItem>> loadShoppingItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kShoppingItems);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ShoppingItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveShoppingItems(List<ShoppingItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kShoppingItems,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<Set<String>> loadCheckedMissingKeys() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kCheckedMissingKeys) ?? [];
    return list.toSet();
  }

  Future<void> saveCheckedMissingKeys(Set<String> keys) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kCheckedMissingKeys, keys.toList());
  }

  Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_kThemeMode);
    return ThemeMode.values.firstWhere(
      (m) => m.name == name,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kThemeMode, mode.name);
  }
}
