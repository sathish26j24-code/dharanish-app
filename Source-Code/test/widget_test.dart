import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pantrymate/app.dart';
import 'package:pantrymate/state/pantry_controller.dart';
import 'package:pantrymate/utils/unit_utils.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('UnitUtils converts compatible weight and volume units', () {
    expect(UnitUtils.convert(1.5, 'kg', 'g'), 1500);
    expect(UnitUtils.convert(500, 'ml', 'L'), 0.5);
    expect(UnitUtils.convert(1, 'kg', 'L'), isNull);
    expect(UnitUtils.normalizeName('  Whole   Milk '), 'whole milk');
  });

  test('PantryController computes missing ingredients, cooks, and restocks',
      () async {
    final controller = PantryController();
    await controller.init();

    // Seed data has Cherry Tomatoes: 200 g in pantry, 80 g (Omelette) + 250 g (Penne) = 330 g needed
    final missing = controller.missingIngredients;
    final tomatoes = missing.firstWhere((m) => m.name == 'Cherry Tomatoes');
    expect(tomatoes.inPantryQty, 200);
    expect(tomatoes.neededQty, 330);
    expect(tomatoes.missingQty, 130);

    // Duplicate check finds existing item case-insensitively
    final match = controller.findPantryMatch('  eggs ');
    expect(match, isNotNull);
    expect(match!.quantity, 8);

    // Quantity adjustment updates pantry
    await controller.adjustPantryQuantity(match.id, -2);
    expect(controller.findPantryMatch('Eggs')!.quantity, 6);

    // Check off missing Heavy Cream and restock into pantry
    final cream = missing.firstWhere((m) => m.name == 'Heavy Cream');
    await controller.toggleMissingIngredientChecked(cream.key);
    final restocked = await controller.restockPantryFromChecked();
    expect(restocked, 1);
    expect(controller.findPantryMatch('Heavy Cream')?.quantity, 200);

    // Cooking Today's Spinach & Tomato Omelette deducts 3 eggs (6 -> 3)
    await controller.toggleMealCooked('mp1');
    expect(controller.findPantryMatch('Eggs')!.quantity, 3);
  });

  testWidgets('PantrymateApp renders and navigates between all 4 tabs',
      (WidgetTester tester) async {
    final controller = PantryController();
    await controller.init();

    await tester.pumpWidget(PantrymateApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Pantrymate'), findsOneWidget);
    expect(find.text('Already at Home? Quick Check'), findsOneWidget);

    await tester.tap(find.text('Pantry'));
    await tester.pumpAndSettle();
    expect(find.text('Basmati Rice'), findsOneWidget);

    await tester.tap(find.text('Meal Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly Plan'), findsOneWidget);

    await tester.tap(find.text('List'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Missing for Meal Plan'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Already at Home? Quick Check'), findsOneWidget);
  });
}
