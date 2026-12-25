import 'package:material_ui/material_ui.dart';

import '../models/pantry_item.dart';
import '../models/shopping_item.dart';
import '../state/pantry_controller.dart';
import '../utils/unit_utils.dart';

Future<void> showAddShoppingItemDialog(
  BuildContext context,
  PantryController controller,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => _AddShoppingItemSheet(controller: controller),
  );
}

class _AddShoppingItemSheet extends StatefulWidget {
  const _AddShoppingItemSheet({required this.controller});

  final PantryController controller;

  @override
  State<_AddShoppingItemSheet> createState() => _AddShoppingItemSheetState();
}

class _AddShoppingItemSheetState extends State<_AddShoppingItemSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  final _noteCtrl = TextEditingController();
  String _unit = 'pcs';
  PantryItem? _pantryMatch;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _onNameChanged(String val) {
    final match = widget.controller.findPantryMatch(val);
    if (match?.id != _pantryMatch?.id) {
      setState(() => _pantryMatch = match);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final qty = double.tryParse(_qtyCtrl.text.trim()) ?? 1;
    await widget.controller.addManualShoppingItem(
      ShoppingItem(
        id: 's_${DateTime.now().microsecondsSinceEpoch}',
        name: _nameCtrl.text.trim(),
        quantity: qty,
        unit: _unit,
        source: ShoppingSource.manual,
        note: _noteCtrl.text.trim(),
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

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
                'Add to Shopping List',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Item name',
                  hintText: 'e.g. Avocado, Coffee Beans',
                  prefixIcon: Icon(Icons.shopping_bag_outlined),
                ),
                onChanged: _onNameChanged,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter item name' : null,
              ),
              if (_pantryMatch != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _pantryMatch!.isOutOfStock
                        ? scheme.surfaceContainerHighest
                        : scheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _pantryMatch!.isOutOfStock
                            ? Icons.info_outline
                            : Icons.warning_amber_rounded,
                        color: _pantryMatch!.isOutOfStock
                            ? scheme.onSurfaceVariant
                            : scheme.onTertiaryContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _pantryMatch!.isOutOfStock
                              ? 'Currently out of stock in your pantry (0 ${_pantryMatch!.unit}).'
                              : 'Duplicate check: You already have ${UnitUtils.formatQty(_pantryMatch!.quantity)} ${_pantryMatch!.unit} in ${_pantryMatch!.location.label}.',
                          style: TextStyle(
                            color: _pantryMatch!.isOutOfStock
                                ? scheme.onSurfaceVariant
                                : scheme.onTertiaryContainer,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _qtyCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Quantity'),
                      validator: (v) {
                        final parsed = double.tryParse((v ?? '').trim());
                        if (parsed == null || parsed <= 0) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _unit,
                      decoration: const InputDecoration(labelText: 'Unit'),
                      items: UnitUtils.commonUnits
                          .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _unit = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'e.g. Brand or size',
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Add Item'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
