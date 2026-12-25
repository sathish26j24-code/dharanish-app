import 'package:material_ui/material_ui.dart';

import '../models/meal_plan_entry.dart';
import '../state/pantry_controller.dart';
import '../utils/unit_utils.dart';
import '../widgets/pantry_item_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final PantryController controller;
  final ValueChanged<int> onNavigateTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _quickCheckCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _quickCheckCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final todayKey = MealPlanEntry.formatDateKey(DateTime.now());
    final todayMeals = c.entriesForDate(todayKey);
    final lowItems = c.lowOrOutStockItems;
    final expiringItems = c.expiringOrExpiredItems;
    final missing = c.missingIngredients;
    final quickMatches = _query.trim().isEmpty ? null : c.searchPantry(_query);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // Quick Duplicate Checker
        Card(
          color: scheme.primaryContainer.withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.search_rounded, color: scheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Already at Home? Quick Check',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _quickCheckCtrl,
                  decoration: InputDecoration(
                    hintText: 'Check before buying (e.g. Milk, Eggs, Rice)...',
                    prefixIcon: const Icon(Icons.qr_code_scanner_outlined),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _quickCheckCtrl.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                if (quickMatches != null) ...[
                  const SizedBox(height: 10),
                  if (quickMatches.isEmpty)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Not in your pantry yet.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => showPantryItemDialog(context, c),
                          icon: const Icon(Icons.add),
                          label: const Text('Add Item'),
                        ),
                      ],
                    )
                  else
                    ...quickMatches.take(4).map(
                          (item) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(item.category.icon,
                                color: scheme.primary),
                            title: Text(
                              item.name,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${UnitUtils.formatQty(item.quantity)} ${item.unit} • ${item.location.label}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () =>
                                      c.adjustPantryQuantity(item.id, -1),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: () =>
                                      c.adjustPantryQuantity(item.id, 1),
                                ),
                              ],
                            ),
                          ),
                        ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Summary Grid
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.65,
          children: [
            _StatCard(
              title: 'Pantry Items',
              value: '${c.pantryItems.length}',
              icon: Icons.kitchen_outlined,
              color: scheme.primary,
              onTap: () => widget.onNavigateTab(1),
            ),
            _StatCard(
              title: 'Missing for Meals',
              value: '${missing.length}',
              icon: Icons.shopping_cart_outlined,
              color: missing.isEmpty ? scheme.primary : scheme.tertiary,
              onTap: () => widget.onNavigateTab(3),
            ),
            _StatCard(
              title: 'Low / Out of Stock',
              value: '${lowItems.length}',
              icon: Icons.warning_amber_rounded,
              color: lowItems.isEmpty ? scheme.primary : scheme.error,
              onTap: () => widget.onNavigateTab(1),
            ),
            _StatCard(
              title: 'Expiring Soon',
              value: '${expiringItems.length}',
              icon: Icons.schedule_outlined,
              color: expiringItems.isEmpty ? scheme.primary : scheme.secondary,
              onTap: () => widget.onNavigateTab(1),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Today's Planned Meals
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Today's Meal Plan",
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () => widget.onNavigateTab(2),
              child: const Text('Open Planner'),
            ),
          ],
        ),
        if (todayMeals.isEmpty)
          Card(
            child: ListTile(
              leading: const Icon(Icons.restaurant_menu_outlined),
              title: const Text('No meals planned for today'),
              subtitle: const Text('Add meals to auto-build your missing list.'),
              trailing: TextButton(
                onPressed: () => widget.onNavigateTab(2),
                child: const Text('Plan'),
              ),
            ),
          )
        else
          ...todayMeals.map((entry) {
            final meal = c.getMealById(entry.mealId);
            if (meal == null) return const SizedBox.shrink();
            final readiness = c.getMealReadiness(
              meal,
              multiplier: entry.servingsMultiplier,
            );
            final allReady = readiness.available == readiness.total;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: entry.isCooked
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHighest,
                  child: Icon(
                    entry.isCooked ? Icons.check : entry.slot.icon,
                    color: entry.isCooked ? scheme.primary : scheme.onSurface,
                  ),
                ),
                title: Text(
                  meal.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    decoration:
                        entry.isCooked ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Text(
                  '${entry.slot.label} • ${readiness.available}/${readiness.total} ingredients in pantry',
                  style: TextStyle(
                    color: allReady || entry.isCooked
                        ? scheme.primary
                        : scheme.error,
                  ),
                ),
                trailing: FilledButton.tonal(
                  onPressed: () => c.toggleMealCooked(entry.id),
                  child: Text(entry.isCooked ? 'Undo' : 'Cook'),
                ),
              ),
            );
          }),

        const SizedBox(height: 16),

        // Low Stock Alerts
        if (lowItems.isNotEmpty) ...[
          Text(
            'Low Stock Alerts',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...lowItems.take(4).map(
                (item) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      item.isOutOfStock
                          ? Icons.error_outline
                          : Icons.warning_amber_rounded,
                      color: scheme.error,
                    ),
                    title: Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${UnitUtils.formatQty(item.quantity)} ${item.unit} left (alert ≤ ${UnitUtils.formatQty(item.minThreshold)})',
                    ),
                    trailing: TextButton.icon(
                      onPressed: () async {
                        await c.addLowStockItemToShoppingList(item);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Added ${item.name} to Shopping List'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.add_shopping_cart, size: 18),
                      label: const Text('Restock'),
                    ),
                  ),
                ),
              ),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: color, size: 22),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                  ),
                ],
              ),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
