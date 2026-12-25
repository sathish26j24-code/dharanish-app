import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../models/meal_plan_entry.dart';
import '../state/pantry_controller.dart';
import '../utils/unit_utils.dart';
import '../widgets/meal_editor_dialog.dart';

class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key, required this.controller});

  final PantryController controller;

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  int _tabIndex = 0; // 0 = Planner, 1 = Recipes
  int _selectedDayOffset = 0;

  DateTime get _selectedDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day)
        .add(Duration(days: _selectedDayOffset));
  }

  String _dayLabel(int offset, DateTime date) {
    if (offset == 0) return 'Today';
    if (offset == 1) return 'Tomorrow';
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${weekdays[date.weekday - 1]} ${date.day}';
  }

  Future<void> _showPlanMealDialog({Meal? preselectedMeal}) async {
    final c = widget.controller;
    if (c.meals.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create a recipe first.')),
      );
      return;
    }

    Meal selectedMeal = preselectedMeal ?? c.meals.first;
    MealSlot selectedSlot = MealSlot.dinner;
    double multiplier = 1.0;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Plan a Meal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Meal>(
                initialValue: selectedMeal,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Recipe'),
                items: c.meals
                    .map(
                      (m) => DropdownMenuItem(
                        value: m,
                        child: Text(m.name, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedMeal = v);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<MealSlot>(
                initialValue: selectedSlot,
                decoration: const InputDecoration(labelText: 'Meal slot'),
                items: MealSlot.values
                    .map(
                      (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedSlot = v);
                },
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Servings scale'),
                  SegmentedButton<double>(
                    segments: const [
                      ButtonSegment(value: 0.5, label: Text('0.5x')),
                      ButtonSegment(value: 1.0, label: Text('1x')),
                      ButtonSegment(value: 2.0, label: Text('2x')),
                    ],
                    selected: {multiplier},
                    onSelectionChanged: (s) =>
                        setDialogState(() => multiplier = s.first),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await c.addMealPlanEntry(
                  MealPlanEntry(
                    id: 'mp_${DateTime.now().microsecondsSinceEpoch}',
                    dateKey: MealPlanEntry.formatDateKey(_selectedDate),
                    slot: selectedSlot,
                    mealId: selectedMeal.id,
                    servingsMultiplier: multiplier,
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Add to Plan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final scheme = Theme.of(context).colorScheme;
    final dateKey = MealPlanEntry.formatDateKey(_selectedDate);
    final entries = c.entriesForDate(dateKey);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(
                  value: 0,
                  icon: Icon(Icons.calendar_today_outlined),
                  label: Text('Weekly Plan'),
                ),
                ButtonSegment(
                  value: 1,
                  icon: Icon(Icons.menu_book_outlined),
                  label: Text('Recipes'),
                ),
              ],
              selected: {_tabIndex},
              onSelectionChanged: (s) => setState(() => _tabIndex = s.first),
            ),
          ),
          if (_tabIndex == 0) ...[
            SizedBox(
              height: 46,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 7,
                itemBuilder: (ctx, i) {
                  final now = DateTime.now();
                  final d = DateTime(now.year, now.month, now.day)
                      .add(Duration(days: i));
                  final count =
                      c.entriesForDate(MealPlanEntry.formatDateKey(d)).length;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        count > 0
                            ? '${_dayLabel(i, d)} ($count)'
                            : _dayLabel(i, d),
                      ),
                      selected: _selectedDayOffset == i,
                      onSelected: (_) => setState(() => _selectedDayOffset = i),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: entries.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.restaurant_outlined,
                              size: 56, color: scheme.outline),
                          const SizedBox(height: 10),
                          const Text('No meals planned for this day.'),
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            onPressed: () => _showPlanMealDialog(),
                            icon: const Icon(Icons.add),
                            label: const Text('Plan a Meal'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                      itemCount: entries.length,
                      itemBuilder: (ctx, i) {
                        final entry = entries[i];
                        final meal = c.getMealById(entry.mealId);
                        if (meal == null) return const SizedBox.shrink();
                        final readiness = c.getMealReadiness(
                          meal,
                          multiplier: entry.servingsMultiplier,
                        );
                        final ready = readiness.available == readiness.total;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(entry.slot.icon,
                                        color: scheme.primary),
                                    const SizedBox(width: 8),
                                    Text(
                                      entry.slot.label,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(color: scheme.primary),
                                    ),
                                    if (entry.servingsMultiplier != 1.0)
                                      Text(
                                        ' • ${UnitUtils.formatQty(entry.servingsMultiplier)}x',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium,
                                      ),
                                    const Spacer(),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () =>
                                          c.removeMealPlanEntry(entry.id),
                                    ),
                                  ],
                                ),
                                Text(
                                  meal.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        decoration: entry.isCooked
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(
                                      ready || entry.isCooked
                                          ? Icons.check_circle_outline
                                          : Icons.shopping_cart_outlined,
                                      size: 16,
                                      color: ready || entry.isCooked
                                          ? scheme.primary
                                          : scheme.error,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        entry.isCooked
                                            ? 'Cooked (ingredients deducted)'
                                            : ready
                                                ? 'All ${readiness.total} ingredients in pantry'
                                                : '${readiness.available}/${readiness.total} in pantry • Missing items added to list',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: ready || entry.isCooked
                                              ? scheme.primary
                                              : scheme.error,
                                        ),
                                      ),
                                    ),
                                    FilledButton.tonal(
                                      onPressed: () =>
                                          c.toggleMealCooked(entry.id),
                                      child: Text(entry.isCooked
                                          ? 'Undo'
                                          : 'Cook & Deduct'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ] else ...[
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                itemCount: c.meals.length,
                itemBuilder: (ctx, i) {
                  final meal = c.meals[i];
                  final readiness = c.getMealReadiness(meal);
                  final ready = readiness.available == readiness.total;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ExpansionTile(
                      shape: const Border(),
                      leading: CircleAvatar(
                        backgroundColor: ready
                            ? scheme.primaryContainer
                            : scheme.surfaceContainerHighest,
                        child: Icon(
                          Icons.restaurant,
                          color: ready ? scheme.primary : scheme.onSurface,
                        ),
                      ),
                      title: Text(
                        meal.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${meal.prepMinutes} min • ${meal.servings} serv • ${readiness.available}/${readiness.total} in pantry',
                        style: TextStyle(
                          color: ready ? scheme.primary : scheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: 'Add to Meal Plan',
                        icon: const Icon(Icons.event_available_outlined),
                        onPressed: () =>
                            _showPlanMealDialog(preselectedMeal: meal),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (meal.description.isNotEmpty) ...[
                                Text(meal.description),
                                const SizedBox(height: 8),
                              ],
                              ...meal.ingredients.map((ing) {
                                final match = c.findPantryMatch(ing.name);
                                final have = match == null
                                    ? 0.0
                                    : (UnitUtils.convert(match.quantity,
                                            match.unit, ing.unit) ??
                                        0.0);
                                final ok = have >= ing.quantity;
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 2),
                                  child: Row(
                                    children: [
                                      Icon(
                                        ok
                                            ? Icons.check_circle
                                            : Icons.cancel_outlined,
                                        size: 16,
                                        color:
                                            ok ? scheme.primary : scheme.error,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(ing.name)),
                                      Text(
                                        '${UnitUtils.formatQty(ing.quantity)} ${ing.unit}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => showMealEditorDialog(
                                        context, c,
                                        existing: meal),
                                    icon: const Icon(Icons.edit_outlined,
                                        size: 18),
                                    label: const Text('Edit'),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => c.deleteMeal(meal.id),
                                    icon: Icon(Icons.delete_outline,
                                        size: 18, color: scheme.error),
                                    label: Text('Delete',
                                        style: TextStyle(color: scheme.error)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tabIndex == 0
            ? () => _showPlanMealDialog()
            : () => showMealEditorDialog(context, c),
        icon: const Icon(Icons.add),
        label: Text(_tabIndex == 0 ? 'Plan Meal' : 'New Recipe'),
      ),
    );
  }
}
