import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/meal_plan_screen.dart';
import 'screens/pantry_screen.dart';
import 'screens/shopping_list_screen.dart';
import 'state/pantry_controller.dart';
import 'theme/app_theme.dart';

class PantrymateApp extends StatefulWidget {
  const PantrymateApp({super.key, this.controller});

  final PantryController? controller;

  @override
  State<PantrymateApp> createState() => _PantrymateAppState();
}

class _PantrymateAppState extends State<PantrymateApp> {
  late final PantryController _controller;
  late final bool _ownsController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? (PantryController()..init());
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _cycleThemeMode() {
    final next = switch (_controller.themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    _controller.setThemeMode(next);
  }

  IconData _themeIcon(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => Icons.brightness_auto_outlined,
      ThemeMode.light => Icons.light_mode_outlined,
      ThemeMode.dark => Icons.dark_mode_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final missingCount = _controller.missingIngredients.length +
            _controller.manualShoppingItems.length;

        return MaterialApp(
          title: 'Pantrymate',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.themeMode,
          home: _controller.isLoading
              ? const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                )
              : Scaffold(
                  appBar: AppBar(
                    title: Row(
                      children: [
                        Icon(
                          Icons.eco_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Pantrymate',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    actions: [
                      IconButton(
                        tooltip: 'Toggle theme (${_controller.themeMode.name})',
                        icon: Icon(_themeIcon(_controller.themeMode)),
                        onPressed: _cycleThemeMode,
                      ),
                      PopupMenuButton<String>(
                        onSelected: (val) async {
                          if (val == 'reset') {
                            await _controller.resetDemoData();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Demo data restored.'),
                                ),
                              );
                            }
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'reset',
                            child: Text('Reset Demo Data'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  body: IndexedStack(
                    index: _selectedIndex,
                    children: [
                      HomeScreen(
                        controller: _controller,
                        onNavigateTab: (idx) =>
                            setState(() => _selectedIndex = idx),
                      ),
                      PantryScreen(controller: _controller),
                      MealPlanScreen(controller: _controller),
                      ShoppingListScreen(controller: _controller),
                    ],
                  ),
                  bottomNavigationBar: NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (idx) =>
                        setState(() => _selectedIndex = idx),
                    destinations: [
                      const NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home),
                        label: 'Home',
                      ),
                      const NavigationDestination(
                        icon: Icon(Icons.kitchen_outlined),
                        selectedIcon: Icon(Icons.kitchen),
                        label: 'Pantry',
                      ),
                      const NavigationDestination(
                        icon: Icon(Icons.calendar_month_outlined),
                        selectedIcon: Icon(Icons.calendar_month),
                        label: 'Meal Plan',
                      ),
                      NavigationDestination(
                        icon: Badge(
                          isLabelVisible: missingCount > 0,
                          label: Text('$missingCount'),
                          child: const Icon(Icons.shopping_cart_outlined),
                        ),
                        selectedIcon: Badge(
                          isLabelVisible: missingCount > 0,
                          label: Text('$missingCount'),
                          child: const Icon(Icons.shopping_cart),
                        ),
                        label: 'List',
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
