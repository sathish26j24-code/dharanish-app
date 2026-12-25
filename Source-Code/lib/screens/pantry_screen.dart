import 'package:material_ui/material_ui.dart';

import '../models/pantry_item.dart';
import '../state/pantry_controller.dart';
import '../utils/unit_utils.dart';
import '../widgets/pantry_item_dialog.dart';

enum _StockFilter { all, lowOrOut, expiring }

class PantryScreen extends StatefulWidget {
  const PantryScreen({super.key, required this.controller});

  final PantryController controller;

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  PantryCategory? _selectedCategory;
  _StockFilter _stockFilter = _StockFilter.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  double _stepForUnit(String unit) {
    final u = unit.toLowerCase();
    if (u == 'g' || u == 'ml') return 50;
    if (u == 'kg' || u == 'l') return 0.5;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final scheme = Theme.of(context).colorScheme;

    final filtered = c.pantryItems.where((item) {
      if (_searchQuery.isNotEmpty &&
          !UnitUtils.normalizeName(item.name)
              .contains(UnitUtils.normalizeName(_searchQuery))) {
        return false;
      }
      if (_selectedCategory != null && item.category != _selectedCategory) {
        return false;
      }
      switch (_stockFilter) {
        case _StockFilter.all:
          return true;
        case _StockFilter.lowOrOut:
          return item.isLowStock || item.isOutOfStock;
        case _StockFilter.expiring:
          return item.isExpiringSoon || item.isExpired;
      }
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search pantry items...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected:
                      _selectedCategory == null && _stockFilter == _StockFilter.all,
                  onSelected: (_) => setState(() {
                    _selectedCategory = null;
                    _stockFilter = _StockFilter.all;
                  }),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Low / Out'),
                  selected: _stockFilter == _StockFilter.lowOrOut,
                  onSelected: (v) => setState(() {
                    _stockFilter = v ? _StockFilter.lowOrOut : _StockFilter.all;
                  }),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Expiring'),
                  selected: _stockFilter == _StockFilter.expiring,
                  onSelected: (v) => setState(() {
                    _stockFilter = v ? _StockFilter.expiring : _StockFilter.all;
                  }),
                ),
                const SizedBox(width: 8),
                ...PantryCategory.values.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: Icon(cat.icon, size: 16),
                      label: Text(cat.label),
                      selected: _selectedCategory == cat,
                      onSelected: (selected) => setState(() {
                        _selectedCategory = selected ? cat : null;
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.kitchen_outlined,
                            size: 56, color: scheme.outline),
                        const SizedBox(height: 10),
                        Text(
                          'No matching pantry items',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        const Text('Tap + to add items you have at home.'),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) {
                      final item = filtered[i];
                      final step = _stepForUnit(item.unit);

                      Color statusColor = scheme.primary;
                      String? statusLabel;
                      if (item.isOutOfStock) {
                        statusColor = scheme.error;
                        statusLabel = 'Out of stock';
                      } else if (item.isLowStock) {
                        statusColor = scheme.tertiary;
                        statusLabel = 'Low stock';
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () =>
                              showPantryItemDialog(context, c, existing: item),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      statusColor.withValues(alpha: 0.14),
                                  child: Icon(item.category.icon,
                                      color: statusColor),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                                fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 2),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: [
                                          Text(
                                            item.location.label,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                    color: scheme
                                                        .onSurfaceVariant),
                                          ),
                                          if (statusLabel != null)
                                            _Badge(
                                              label: statusLabel,
                                              color: statusColor,
                                            ),
                                          if (item.isExpired)
                                            _Badge(
                                              label: 'Expired',
                                              color: scheme.error,
                                            )
                                          else if (item.isExpiringSoon)
                                            _Badge(
                                              label: 'Expiring soon',
                                              color: scheme.secondary,
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Decrease quantity',
                                      icon: const Icon(
                                          Icons.remove_circle_outline),
                                      onPressed: () =>
                                          c.adjustPantryQuantity(item.id, -step),
                                    ),
                                    Container(
                                      constraints:
                                          const BoxConstraints(minWidth: 56),
                                      alignment: Alignment.center,
                                      child: Text(
                                        '${UnitUtils.formatQty(item.quantity)} ${item.unit}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Increase quantity',
                                      icon:
                                          const Icon(Icons.add_circle_outline),
                                      onPressed: () =>
                                          c.adjustPantryQuantity(item.id, step),
                                    ),
                                    PopupMenuButton<String>(
                                      onSelected: (val) {
                                        if (val == 'edit') {
                                          showPantryItemDialog(context, c,
                                              existing: item);
                                        } else if (val == 'restock') {
                                          c.addLowStockItemToShoppingList(item);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  'Added ${item.name} to Shopping List'),
                                            ),
                                          );
                                        } else if (val == 'delete') {
                                          c.deletePantryItem(item.id);
                                        }
                                      },
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(
                                            value: 'edit',
                                            child: Text('Edit')),
                                        PopupMenuItem(
                                            value: 'restock',
                                            child: Text('Add to Shopping List')),
                                        PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Delete')),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showPantryItemDialog(context, c),
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
