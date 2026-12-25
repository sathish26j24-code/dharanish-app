import 'package:material_ui/material_ui.dart';

import '../models/pantry_item.dart';
import '../state/pantry_controller.dart';
import '../utils/unit_utils.dart';

Future<void> showPantryItemDialog(
  BuildContext context,
  PantryController controller, {
  PantryItem? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => _PantryItemSheet(
      controller: controller,
      existing: existing,
    ),
  );
}

class _PantryItemSheet extends StatefulWidget {
  const _PantryItemSheet({
    required this.controller,
    this.existing,
  });

  final PantryController controller;
  final PantryItem? existing;

  @override
  State<_PantryItemSheet> createState() => _PantryItemSheetState();
}

class _PantryItemSheetState extends State<_PantryItemSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _qtyCtrl;
  late TextEditingController _minCtrl;
  late PantryCategory _category;
  late StorageLocation _location;
  late String _unit;
  DateTime? _expiryDate;
  PantryItem? _duplicateMatch;
  PantryItem? _editingItem;

  @override
  void initState() {
    super.initState();
    _editingItem = widget.existing;
    _initFromItem(_editingItem);
  }

  void _initFromItem(PantryItem? item) {
    _nameCtrl = TextEditingController(text: item?.name ?? '');
    _qtyCtrl = TextEditingController(
      text: item != null ? UnitUtils.formatQty(item.quantity) : '1',
    );
    _minCtrl = TextEditingController(
      text: item != null ? UnitUtils.formatQty(item.minThreshold) : '1',
    );
    _category = item?.category ?? PantryCategory.produce;
    _location = item?.location ?? StorageLocation.pantryShelf;
    _unit = item?.unit ?? 'pcs';
    _expiryDate = item?.expiryDate;
    _duplicateMatch = null;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _minCtrl.dispose();
    super.dispose();
  }

  void _onNameChanged(String value) {
    if (_editingItem != null) return;
    final match = widget.controller.findPantryMatch(value);
    if (match?.id != _duplicateMatch?.id) {
      setState(() => _duplicateMatch = match);
    }
  }

  void _switchToExisting(PantryItem item) {
    setState(() {
      _editingItem = item;
      _nameCtrl.text = item.name;
      _qtyCtrl.text = UnitUtils.formatQty(item.quantity);
      _minCtrl.text = UnitUtils.formatQty(item.minThreshold);
      _category = item.category;
      _location = item.location;
      _unit = UnitUtils.commonUnits.contains(item.unit) ? item.unit : 'pcs';
      _expiryDate = item.expiryDate;
      _duplicateMatch = null;
    });
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? now.add(const Duration(days: 7)),
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() => _expiryDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final qty = double.tryParse(_qtyCtrl.text.trim()) ?? 0;
    final minThreshold = double.tryParse(_minCtrl.text.trim()) ?? 1;

    final item = PantryItem(
      id: _editingItem?.id ?? 'p_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      category: _category,
      quantity: qty,
      unit: _unit,
      minThreshold: minThreshold,
      location: _location,
      expiryDate: _expiryDate,
      updatedAt: DateTime.now(),
    );

    await widget.controller.upsertPantryItem(item);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isEditing = _editingItem != null;
    final units = UnitUtils.commonUnits.contains(_unit)
        ? UnitUtils.commonUnits
        : [...UnitUtils.commonUnits, _unit];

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
                isEditing ? 'Update Pantry Item' : 'Add Pantry Item',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Item name',
                  hintText: 'e.g. Whole Milk, Eggs, Basmati Rice',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                onChanged: _onNameChanged,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter item name' : null,
              ),
              if (_duplicateMatch != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded,
                          color: scheme.onTertiaryContainer),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Already at home: ${UnitUtils.formatQty(_duplicateMatch!.quantity)} ${_duplicateMatch!.unit} in ${_duplicateMatch!.location.label}',
                          style: TextStyle(
                            color: scheme.onTertiaryContainer,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _switchToExisting(_duplicateMatch!),
                        child: const Text('Edit Existing'),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _qtyCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                      ),
                      validator: (v) {
                        final parsed = double.tryParse((v ?? '').trim());
                        if (parsed == null || parsed < 0) {
                          return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      initialValue: _unit,
                      decoration: const InputDecoration(labelText: 'Unit'),
                      items: units
                          .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _unit = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _minCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Low alert',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<PantryCategory>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: PantryCategory.values
                          .map((c) =>
                              DropdownMenuItem(value: c, child: Text(c.label)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<StorageLocation>(
                      initialValue: _location,
                      decoration: const InputDecoration(labelText: 'Location'),
                      items: StorageLocation.values
                          .map((l) =>
                              DropdownMenuItem(value: l, child: Text(l.label)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _location = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
                ),
                leading: const Icon(Icons.event_outlined),
                title: Text(
                  _expiryDate == null
                      ? 'Expiry date (optional)'
                      : 'Expires: ${_expiryDate!.year}-${_expiryDate!.month.toString().padLeft(2, '0')}-${_expiryDate!.day.toString().padLeft(2, '0')}',
                ),
                trailing: _expiryDate != null
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _expiryDate = null),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: _pickExpiryDate,
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: Text(isEditing ? 'Save Changes' : 'Add to Pantry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
