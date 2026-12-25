import 'package:material_ui/material_ui.dart';

import '../state/pantry_controller.dart';
import '../utils/unit_utils.dart';
import '../widgets/add_shopping_item_dialog.dart';

class ShoppingListScreen extends StatelessWidget {
  const ShoppingListScreen({super.key, required this.controller});

  final PantryController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final scheme = Theme.of(context).colorScheme;
    final missing = c.missingIngredients;
    final manual = c.manualShoppingItems;
    final checkedCount = c.checkedShoppingCount;

    return Scaffold(
      body: Column(
        children: [
          if (checkedCount > 0)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.inventory_outlined,
                      color: scheme.onPrimaryContainer),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '$checkedCount item${checkedCount == 1 ? '' : 's'} checked as bought',
                      style: TextStyle(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: () async {
                      final count = await c.restockPantryFromChecked();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Restocked $count item${count == 1 ? '' : 's'} into Pantry!',
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text('Restock Pantry'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: (missing.isEmpty && manual.isEmpty)
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_outline,
                            size: 56, color: scheme.primary),
                        const SizedBox(height: 10),
                        Text(
                          'Nothing missing!',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'All planned meal ingredients are in your pantry.',
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                    children: [
                      if (missing.isNotEmpty) ...[
                        Row(
                          children: [
                            Icon(Icons.auto_awesome,
                                size: 18, color: scheme.primary),
                            const SizedBox(width: 6),
                            Text(
                              'Missing for Meal Plan (${missing.length})',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...missing.map(
                          (item) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: CheckboxListTile(
                              value: item.isChecked,
                              onChanged: (_) =>
                                  c.toggleMissingIngredientChecked(item.key),
                              title: Text(
                                '${item.name} — ${UnitUtils.formatQty(item.missingQty)} ${item.unit}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  decoration: item.isChecked
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Text(
                                'Need ${UnitUtils.formatQty(item.neededQty)} • Have ${UnitUtils.formatQty(item.inPantryQty)} ${item.unit}\nFor: ${item.mealNames.join(', ')}',
                              ),
                              isThreeLine: true,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (manual.isNotEmpty) ...[
                        Text(
                          'Additional & Restock Items (${manual.length})',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        ...manual.map((item) {
                          final pantryMatch = c.findPantryMatch(item.name);
                          final hasAtHome = pantryMatch != null &&
                              pantryMatch.quantity > 0;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: CheckboxListTile(
                              value: item.isChecked,
                              onChanged: (_) =>
                                  c.toggleManualShoppingItem(item.id),
                              title: Text(
                                '${item.name} — ${UnitUtils.formatQty(item.quantity)} ${item.unit}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  decoration: item.isChecked
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (item.note.isNotEmpty) Text(item.note),
                                  if (hasAtHome)
                                    Text(
                                      'At home: ${UnitUtils.formatQty(pantryMatch.quantity)} ${pantryMatch.unit}',
                                      style: TextStyle(
                                        color: scheme.tertiary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                ],
                              ),
                              secondary: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () =>
                                    c.deleteManualShoppingItem(item.id),
                              ),
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddShoppingItemDialog(context, c),
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }
}
