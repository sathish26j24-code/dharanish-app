# Pantrymate

**Stop buying duplicates. Know what is already at home and shop only for what your planned meals actually need.**

Pantrymate is an offline-first Flutter mobile and web application that helps households track pantry inventory, plan meals, auto-generate missing ingredient shopping lists, and update quantities as they cook or restock.

## Features

- **Home Dashboard & Quick Duplicate Check**: Instantly search *"Already at Home?"* before buying, view low-stock and expiring-soon alerts, and track today's planned meals.
- **Pantry Inventory**: Categorized storage (`Produce`, `Dairy & Eggs`, `Grains & Pasta`, `Protein`, `Spices & Oils`, `Beverages`, `Snacks`, `Other`), storage locations (`Pantry Shelf`, `Fridge`, `Freezer`), inline `-` / `+` quantity steppers, expiry tracking, and live duplicate detection when adding items.
- **Meal Plan & Recipe Library**: Plan meals across a 7-day schedule (`Breakfast`, `Lunch`, `Dinner`, `Snack`) with servings scaling (`0.5x`, `1x`, `2x`), view pantry readiness per recipe, create/edit custom recipes, and **Cook & Deduct** to automatically subtract used ingredients from the pantry.
- **Auto-Computed Missing Ingredient List**: Aggregates required ingredients across un-cooked planned meals, converts compatible units (`g`/`kg`, `ml`/`L`/`cups`/`tbsp`/`tsp`), and calculates the exact shortfall (`Need - Have = Missing`). Check off bought items and tap **Restock Pantry** to move them back into inventory.
- **Offline-First & Material 3**: Local persistence via `shared_preferences` with Light, Dark, and System theme support.

## Project Structure

```text
Common-Template/
├── Source-Code/
│   ├── lib/
│   │   ├── data/          # Initial seed data
│   │   ├── models/        # PantryItem, Meal, MealPlanEntry, ShoppingItem
│   │   ├── screens/       # Home, Pantry, MealPlan, ShoppingList screens
│   │   ├── services/      # SharedPreferences persistence
│   │   ├── state/         # PantryController (ChangeNotifier)
│   │   ├── theme/         # Material 3 light & dark themes
│   │   ├── utils/         # Unit conversion & formatting
│   │   └── widgets/       # Bottom-sheet editors with duplicate checks
│   └── test/              # Unit & widget tests
├── apk/                   # Release APK output (pantrymate-1.0.0.apk)
└── README.md
```

## Getting Started

```powershell
cd Source-Code
flutter pub get
flutter test
flutter run -d chrome --web-port=8080
```

### Build Android APK

```powershell
cd Source-Code
flutter build apk --release
```
