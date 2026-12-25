import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../state/pantry_controller.dart';
import '../utils/unit_utils.dart';

Future<void> showMealEditorDialog(
  BuildContext context,
  PantryController controller, {
  Meal? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => _MealEditorSheet(
      controller: controller,
      existing: existing,
    ),
  );
}

class _IngredientRowData {
  _IngredientRowData({
    required this.nameCtrl,
    required this.qtyCtrl,
    required this.unit,
  });

  final TextEditingController nameCtrl;
  final TextEditingController qtyCtrl;
  String unit;

  void dispose() {
    nameCtrl.dispose();
    qtyCtrl.dispose();
  }
}

class _MealEditorSheet extends StatefulWidget {
  const _MealEditorSheet({
    required this.controller,
    this.existing,
  });

  final PantryController controller;
  final Meal? existing;

  @override
  State<_MealEditorSheet> createState() => _MealEditorSheetState();
}

class _MealEditorSheetState extends State<_MealEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _servingsCtrl;
  late TextEditingController _prepCtrl;
  late List<_IngredientRowData> _rows;

  @override
  void initState() {
    super.initState();
    final m = widget.existing;
    _nameCtrl = TextEditingController(text: m?.name ?? '');
    _descCtrl = TextEditingController(text: m?.description ?? '');
    _servingsCtrl = TextEditingController(text: '${m?.servings ?? 2}');
    _prepCtrl = TextEditingController(text: '${m?.prepMinutes ?? 20}');

    if (m != null && m.ingredients.isNotEmpty) {
      _rows = m.ingredients
          .map(
            (i) => _IngredientRowData(
              nameCtrl: TextEditingController(text: i.name),
              qtyCtrl: TextEditingController(text: UnitUtils.formatQty(i.quantity)),
              unit: UnitUtils.commonUnits.contains(i.unit) ? i.unit : 'pcs',
            ),
          )
          .toList();
    } else {
      _rows = [
        _IngredientRowData(
          nameCtrl: TextEditingController(),
          qtyCtrl: TextEditingController(text: '1'),
          unit: 'pcs',
        ),
      ];
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _servingsCtrl.dispose();
    _prepCtrl.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _addIngredientRow() {
    setState(() {
      _rows.add(
        _IngredientRowData(
          nameCtrl: TextEditingController(),
          qtyCtrl: TextEditingController(text: '1'),
          unit: 'pcs',
        ),
      );
    });
  }

  void _removeRow(int index) {
    if (_rows.length <= 1) return;
    setState(() {
      _rows[index].dispose();
      _rows.removeAt(index);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final ingredients = <MealIngredient>[];
    for (final row in _rows) {
      final name = row.nameCtrl.text.trim();
      final qty = double.tryParse(row.qtyCtrl.text.trim()) ?? 0;
      if (name.isEmpty || qty <= 0) continue;
      ingredients.add(MealIngredient(name: name, quantity: qty, unit: row.unit));
    }

    if (ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one valid ingredient.')),
      );
      return;
    }

    final meal = Meal(
      id: widget.existing?.id ?? 'm_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      servings: int.tryParse(_servingsCtrl.text.trim()) ?? 2,
      prepMinutes: int.tryParse(_prepCtrl.text.trim()) ?? 20,
      ingredients: ingredients,
    );

    await widget.controller.upsertMeal(meal);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.existing != null ? 'Edit Recipe' : 'New Recipe',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Meal name',
                  hintText: 'e.g. Veggie Stir Fry',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter meal name' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Short note (optional)',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _servingsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Servings'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _prepCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Prep (min)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Ingredients',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  TextButton.icon(
                    onPressed: _addIngredientRow,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Ingredient'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ...List.generate(_rows.length, (i) {
                final row = _rows[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: row.nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            hintText: 'Ingredient',
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: row.qtyCtrl,
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(hintText: 'Qty'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          initialValue: row.unit,
                          decoration: const InputDecoration(),
                          items: UnitUtils.commonUnits
                              .map((u) =>
                                  DropdownMenuItem(value: u, child: Text(u)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => row.unit = v);
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed:
                            _rows.length > 1 ? () => _removeRow(i) : null,
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: const Text('Save Recipe'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
