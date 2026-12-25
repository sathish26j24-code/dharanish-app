import '../models/meal.dart';
import '../models/meal_plan_entry.dart';
import '../models/pantry_item.dart';
import '../models/shopping_item.dart';

class SeedData {
  static List<PantryItem> initialPantry() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      PantryItem(
        id: 'p1',
        name: 'Eggs',
        category: PantryCategory.dairy,
        quantity: 8,
        unit: 'pcs',
        minThreshold: 4,
        location: StorageLocation.fridge,
        expiryDate: today.add(const Duration(days: 9)),
        updatedAt: now,
      ),
      PantryItem(
        id: 'p2',
        name: 'Whole Milk',
        category: PantryCategory.dairy,
        quantity: 1.5,
        unit: 'L',
        minThreshold: 0.5,
        location: StorageLocation.fridge,
        expiryDate: today.add(const Duration(days: 2)),
        updatedAt: now,
      ),
      PantryItem(
        id: 'p3',
        name: 'Basmati Rice',
        category: PantryCategory.grains,
        quantity: 1.2,
        unit: 'kg',
        minThreshold: 0.5,
        location: StorageLocation.pantryShelf,
        updatedAt: now,
      ),
      PantryItem(
        id: 'p4',
        name: 'Penne Pasta',
        category: PantryCategory.grains,
        quantity: 400,
        unit: 'g',
        minThreshold: 250,
        location: StorageLocation.pantryShelf,
        updatedAt: now,
      ),
      PantryItem(
        id: 'p5',
        name: 'Olive Oil',
        category: PantryCategory.spices,
        quantity: 350,
        unit: 'ml',
        minThreshold: 150,
        location: StorageLocation.pantryShelf,
        updatedAt: now,
      ),
      PantryItem(
        id: 'p6',
        name: 'Garlic',
        category: PantryCategory.produce,
        quantity: 4,
        unit: 'pcs',
        minThreshold: 2,
        location: StorageLocation.pantryShelf,
        updatedAt: now,
      ),
      PantryItem(
        id: 'p7',
        name: 'Cherry Tomatoes',
        category: PantryCategory.produce,
        quantity: 200,
        unit: 'g',
        minThreshold: 150,
        location: StorageLocation.fridge,
        expiryDate: today.add(const Duration(days: 3)),
        updatedAt: now,
      ),
      PantryItem(
        id: 'p8',
        name: 'Spinach',
        category: PantryCategory.produce,
        quantity: 100,
        unit: 'g',
        minThreshold: 150,
        location: StorageLocation.fridge,
        expiryDate: today.add(const Duration(days: 1)),
        updatedAt: now,
      ),
      PantryItem(
        id: 'p9',
        name: 'Chicken Breast',
        category: PantryCategory.protein,
        quantity: 500,
        unit: 'g',
        minThreshold: 300,
        location: StorageLocation.freezer,
        updatedAt: now,
      ),
      PantryItem(
        id: 'p10',
        name: 'Rolled Oats',
        category: PantryCategory.grains,
        quantity: 300,
        unit: 'g',
        minThreshold: 200,
        location: StorageLocation.pantryShelf,
        updatedAt: now,
      ),
      PantryItem(
        id: 'p11',
        name: 'Sourdough Bread',
        category: PantryCategory.grains,
        quantity: 4,
        unit: 'pcs',
        minThreshold: 2,
        location: StorageLocation.pantryShelf,
        expiryDate: today.add(const Duration(days: 2)),
        updatedAt: now,
      ),
      PantryItem(
        id: 'p12',
        name: 'Soy Sauce',
        category: PantryCategory.spices,
        quantity: 80,
        unit: 'ml',
        minThreshold: 100,
        location: StorageLocation.pantryShelf,
        updatedAt: now,
      ),
    ];
  }

  static List<Meal> initialMeals() {
    return const [
      Meal(
        id: 'm1',
        name: 'Spinach & Tomato Omelette',
        description: 'Quick protein-packed breakfast using fresh fridge greens.',
        servings: 1,
        prepMinutes: 10,
        ingredients: [
          MealIngredient(name: 'Eggs', quantity: 3, unit: 'pcs'),
          MealIngredient(name: 'Spinach', quantity: 60, unit: 'g'),
          MealIngredient(name: 'Cherry Tomatoes', quantity: 80, unit: 'g'),
          MealIngredient(name: 'Olive Oil', quantity: 15, unit: 'ml'),
        ],
      ),
      Meal(
        id: 'm2',
        name: 'Garlic Chicken & Rice Bowl',
        description: 'Savory pan-seared chicken with steamed basmati rice.',
        servings: 2,
        prepMinutes: 25,
        ingredients: [
          MealIngredient(name: 'Chicken Breast', quantity: 400, unit: 'g'),
          MealIngredient(name: 'Basmati Rice', quantity: 250, unit: 'g'),
          MealIngredient(name: 'Garlic', quantity: 2, unit: 'pcs'),
          MealIngredient(name: 'Soy Sauce', quantity: 30, unit: 'ml'),
          MealIngredient(name: 'Olive Oil', quantity: 20, unit: 'ml'),
        ],
      ),
      Meal(
        id: 'm3',
        name: 'Creamy Tomato Penne',
        description: 'Comforting weeknight pasta with garlic and cherry tomatoes.',
        servings: 2,
        prepMinutes: 20,
        ingredients: [
          MealIngredient(name: 'Penne Pasta', quantity: 250, unit: 'g'),
          MealIngredient(name: 'Cherry Tomatoes', quantity: 250, unit: 'g'),
          MealIngredient(name: 'Heavy Cream', quantity: 200, unit: 'ml'),
          MealIngredient(name: 'Garlic', quantity: 2, unit: 'pcs'),
          MealIngredient(name: 'Parmesan Cheese', quantity: 60, unit: 'g'),
        ],
      ),
      Meal(
        id: 'm4',
        name: 'Avocado Sourdough Toast',
        description: 'Crispy toasted sourdough topped with mashed avocado and egg.',
        servings: 1,
        prepMinutes: 8,
        ingredients: [
          MealIngredient(name: 'Sourdough Bread', quantity: 2, unit: 'pcs'),
          MealIngredient(name: 'Avocado', quantity: 1, unit: 'pcs'),
          MealIngredient(name: 'Eggs', quantity: 2, unit: 'pcs'),
        ],
      ),
      Meal(
        id: 'm5',
        name: 'Berry Milk Oatmeal',
        description: 'Warm rolled oats simmered in milk with fresh berries.',
        servings: 1,
        prepMinutes: 10,
        ingredients: [
          MealIngredient(name: 'Rolled Oats', quantity: 80, unit: 'g'),
          MealIngredient(name: 'Whole Milk', quantity: 250, unit: 'ml'),
          MealIngredient(name: 'Blueberries', quantity: 100, unit: 'g'),
        ],
      ),
    ];
  }

  static List<MealPlanEntry> initialMealPlan() {
    final now = DateTime.now();
    final todayKey = MealPlanEntry.formatDateKey(now);
    final tomorrowKey =
        MealPlanEntry.formatDateKey(now.add(const Duration(days: 1)));

    return [
      MealPlanEntry(
        id: 'mp1',
        dateKey: todayKey,
        slot: MealSlot.breakfast,
        mealId: 'm1',
      ),
      MealPlanEntry(
        id: 'mp2',
        dateKey: todayKey,
        slot: MealSlot.dinner,
        mealId: 'm3',
      ),
      MealPlanEntry(
        id: 'mp3',
        dateKey: tomorrowKey,
        slot: MealSlot.breakfast,
        mealId: 'm4',
      ),
      MealPlanEntry(
        id: 'mp4',
        dateKey: tomorrowKey,
        slot: MealSlot.lunch,
        mealId: 'm2',
      ),
    ];
  }

  static List<ShoppingItem> initialShoppingItems() {
    return const [
      ShoppingItem(
        id: 's1',
        name: 'Coffee Beans',
        quantity: 1,
        unit: 'pack',
        source: ShoppingSource.manual,
        note: 'Dark roast',
      ),
    ];
  }
}
