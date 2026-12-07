import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'routes.dart';
import 'screens/categories/categories_screen.dart';
import 'screens/favourites/favourites_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'state/settings_controller.dart';
import 'theme.dart';

/// Root widget configuring theming, localization, named routes, and the navigation shell.
class UFetchApp extends StatelessWidget {
  const UFetchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      locale: context.watch<SettingsController>().locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      initialRoute: AppRoutes.shell,
      onGenerateRoute: (settings) => onGenerateAppRoute(settings, (_) => const AppShell()),
    );
  }
}

/// Top-level navigation shell with bottom bar in portrait and rail in landscape.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  /// Switches the active tab from a descendant widget (for example, Home shortcuts).
  static void selectTab(BuildContext context, int index) {
    context.findAncestorStateOfType<_AppShellState>()?._selectTab(index);
  }

  @override
  State<AppShell> createState() => _AppShellState();
}

class _TabSpec {
  const _TabSpec({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.page,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String Function(AppLocalizations l10n) label;
  final Widget page;
}

class _AppShellState extends State<AppShell> {
  static final _tabs = [
    _TabSpec(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: (l10n) => l10n.navHome,
      page: const HomeScreen(),
    ),
    _TabSpec(
      icon: Icons.category_outlined,
      selectedIcon: Icons.category,
      label: (l10n) => l10n.navCategories,
      page: const CategoriesScreen(),
    ),
    _TabSpec(
      icon: Icons.star_outline,
      selectedIcon: Icons.star,
      label: (l10n) => l10n.navFavourites,
      page: const FavouritesScreen(),
    ),
    _TabSpec(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      label: (l10n) => l10n.navSettings,
      page: const SettingsScreen(),
    ),
  ];

  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (index < 0 || index >= _tabs.length || index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final useRail = MediaQuery.sizeOf(context).width >= 600 ||
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final title = _selectedIndex == 0 ? l10n.appTitle : _tabs[_selectedIndex].label(l10n);
    final body = IndexedStack(
      index: _selectedIndex,
      children: [for (final tab in _tabs) tab.page],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: l10n.navSearch,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.search),
          ),
        ],
      ),
      body: useRail
          ? Row(
              children: [
                SafeArea(
                  top: false,
                  bottom: false,
                  right: false,
                  child: _buildRail(l10n),
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(child: body),
              ],
            )
          : body,
      bottomNavigationBar: useRail ? null : _buildNavigationBar(l10n),
    );
  }

  Widget _buildNavigationBar(AppLocalizations l10n) {
    return NavigationBar(
      selectedIndex: _selectedIndex,
      onDestinationSelected: _selectTab,
      destinations: [
        for (final tab in _tabs)
          NavigationDestination(
            icon: Icon(tab.icon),
            selectedIcon: Icon(tab.selectedIcon),
            label: tab.label(l10n),
          ),
      ],
    );
  }

  Widget _buildRail(AppLocalizations l10n) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final tab in _tabs)
                  NavigationRailDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.selectedIcon),
                    label: Text(tab.label(l10n)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
