import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/responsive/breakpoints.dart';
import '../../providers/salon_providers.dart';
import '../agenda/agenda_screen.dart';
import '../catalog/catalog_screen.dart';
import '../clients/clients_screen.dart';
import '../settings/settings_screen.dart';
import '../workers/workers_screen.dart';

class AdaptiveSalonShell extends ConsumerWidget {
  const AdaptiveSalonShell({super.key});

  static const _screens = [
    AgendaScreen(),
    ClientsScreen(),
    WorkersScreen(),
    CatalogScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabIndex = ref.watch(currentTabProvider);
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);
    final isTablet = context.isTablet;
    final isWideTablet = context.isWideTablet;
    final scheme = Theme.of(context).colorScheme;

    final destinations = [
      (
        label: strings.navAgenda,
        icon: Icons.calendar_today_outlined,
        selectedIcon: Icons.calendar_today,
      ),
      (
        label: strings.navClients,
        icon: Icons.people_outline,
        selectedIcon: Icons.people,
      ),
      (
        label: strings.navWorkers,
        icon: Icons.content_cut_outlined,
        selectedIcon: Icons.content_cut,
      ),
      (
        label: strings.navCatalog,
        icon: Icons.spa_outlined,
        selectedIcon: Icons.spa,
      ),
      (
        label: strings.navSettings,
        icon: Icons.tune_outlined,
        selectedIcon: Icons.tune,
      ),
    ];

    void selectTab(int i) => ref.read(currentTabProvider.notifier).state = i;

    void toggleTheme() {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      ref.read(settingsProvider.notifier).update(
            settings.copyWith(
              themeMode: isDark ? ThemeMode.light : ThemeMode.dark,
            ),
          );
    }

    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: tabIndex,
              onDestinationSelected: selectTab,
              extended: isWideTablet,
              minWidth: 76,
              minExtendedWidth: 214,
              labelType: isWideTablet
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              leading: Padding(
                padding: EdgeInsets.fromLTRB(
                    isWideTablet ? 14 : 8, 18, isWideTablet ? 14 : 8, 18),
                child: isWideTablet
                    ? SizedBox(
                        width: 186,
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                Icons.content_cut_rounded,
                                color: scheme.onPrimary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Text(
                                settings.salonName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.3,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          Icons.content_cut_rounded,
                          color: scheme.onPrimary,
                          size: 20,
                        ),
                      ),
              ),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: IconButton.filledTonal(
                      tooltip: strings.theme,
                      onPressed: toggleTheme,
                      icon: Icon(
                        Theme.of(context).brightness == Brightness.dark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: IndexedStack(
                index: tabIndex,
                children: _screens,
              ),
            ),
          ],
        ),
      );
    }

    // Phone layout (iPhone & Android phones)
    return Scaffold(
      body: IndexedStack(
        index: tabIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: NavigationBar(
          selectedIndex: tabIndex,
          onDestinationSelected: selectTab,
          destinations: [
            for (final d in destinations)
              NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label,
              ),
          ],
        ),
      ),
    );
  }
}
