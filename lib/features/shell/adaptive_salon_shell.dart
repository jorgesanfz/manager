import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/responsive/breakpoints.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../providers/salon_providers.dart';
import '../agenda/agenda_screen.dart';
import '../agenda/widgets/quick_checkout_sheet.dart';
import '../catalog/catalog_screen.dart';
import '../clients/clients_screen.dart';
import '../settings/settings_screen.dart';
import '../workers/workers_screen.dart';

class AdaptiveSalonShell extends ConsumerStatefulWidget {
  const AdaptiveSalonShell({super.key});

  @override
  ConsumerState<AdaptiveSalonShell> createState() => _AdaptiveSalonShellState();
}

class _AdaptiveSalonShellState extends ConsumerState<AdaptiveSalonShell> {
  late DateTime _clock;
  Timer? _timer;

  static const _screens = [
    AgendaScreen(),
    ClientsScreen(),
    WorkersScreen(),
    CatalogScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _clock = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() => _clock = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabIndex = ref.watch(currentTabProvider);
    final settings = ref.watch(settingsProvider);
    final data = ref.watch(salonProvider);
    final selectedDate = ref.watch(selectedDateProvider);
    final strings = AppStrings(settings.languageCode);
    final isTablet = context.isTablet;
    final isWideTablet = context.isWideTablet;
    final k = context.k;

    void selectTab(int i) => ref.read(currentTabProvider.notifier).state = i;

    void toggleTheme() {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      ref.read(settingsProvider.notifier).update(
            settings.copyWith(
              themeMode: isDark ? ThemeMode.light : ThemeMode.dark,
            ),
          );
    }

    // Telemetry metrics for Tablet Swiss Ticker Bar
    final dayAppts = data
        .appointmentsForDay(selectedDate)
        .where((a) => a.status.isActive)
        .toList();
    final dayRevenue =
        dayAppts.fold<double>(0, (sum, a) => sum + a.totalPrice);
    final requiredMin = ref.watch(draftDurationMinutesProvider);
    final draft = ref.watch(bookingDraftProvider);
    final nextGap = data.findNextFittingGap(
      fromDay: selectedDate,
      openHour: settings.openHour,
      closeHour: settings.closeHour,
      minDurationMinutes: requiredMin,
      workerId: draft.workerId,
    );
    final nextGapWorker =
        nextGap?.workerId != null ? data.workerById(nextGap!.workerId!) : null;

    if (isTablet) {
      final tabletTabs = [
        ('01', strings.navAgenda.toUpperCase()),
        ('02', strings.navClients.toUpperCase()),
        ('03', strings.navWorkers.toUpperCase()),
        ('04', strings.navCatalog.toUpperCase()),
        ('05', strings.navSettings.toUpperCase()),
      ];

      final monthShort = strings.monthFull(selectedDate.month).substring(0, 3);

      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // KINETIC MONO Swiss Top Telemetry Ticker Bar
              Container(
                key: const Key('kinetic_tablet_topbar'),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: k.panel,
                  border: Border(bottom: BorderSide(color: k.line, width: 2)),
                ),
                child: Row(
                  children: [
                    // Live Digital Clock + LIVE Signal Badge
                    Text(
                      Formatters.time(_clock),
                      style: KineticText.mono(
                        size: 21,
                        weight: FontWeight.w900,
                        color: k.ink,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      color: k.signal,
                      child: Text(
                        'LIVE · ${selectedDate.day.toString().padLeft(2, '0')} ${monthShort.toUpperCase()}',
                        style: KineticText.mono(
                          size: 10.5,
                          weight: FontWeight.w900,
                          color: k.onSignal,
                        ),
                      ),
                    ),
                    if (isWideTablet && nextGap != null) ...[
                      const SizedBox(width: 12),
                      InkWell(
                        onTap: () {
                          selectTab(0);
                          ref.read(selectedDateProvider.notifier).state =
                              DateTime(
                            nextGap.startTime.year,
                            nextGap.startTime.month,
                            nextGap.startTime.day,
                          );
                          ref.read(selectedAppointmentIdProvider.notifier).state =
                              null;
                          ref.read(bookingDraftProvider.notifier).state = ref
                              .read(bookingDraftProvider)
                              .copyWith(
                                stagedSlot: nextGap.startTime,
                                workerId: nextGap.workerId,
                              );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            border: Border.all(color: k.softLine, width: 1.2),
                          ),
                          child: Text(
                            '${strings.nextFree}: ${Formatters.time(nextGap.startTime)}${nextGapWorker != null ? ' ${nextGapWorker.name.split(' ').first.toUpperCase()}' : ''}',
                            style: KineticText.mono(
                              size: 10.5,
                              weight: FontWeight.w800,
                              color: k.muted,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 12),

                    // Indexed Swiss Section Tabs (scrollable if tight)
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (int i = 0; i < tabletTabs.length; i++) ...[
                                _SwissNavTab(
                                  indexCode: tabletTabs[i].$1,
                                  label: tabletTabs[i].$2,
                                  selected: tabIndex == i,
                                  compact: !isWideTablet,
                                  onTap: () => selectTab(i),
                                ),
                                if (i < tabletTabs.length - 1)
                                  SizedBox(width: isWideTablet ? 12 : 6),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Daily Revenue / Quick Checkout Trigger
                    InkWell(
                      onTap: () =>
                          showQuickCheckoutModal(context, selectedDate),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: k.bg,
                          border: Border.all(color: k.line, width: 1.5),
                        ),
                        child: Text(
                          Formatters.price(dayRevenue,
                              symbol: settings.currencySymbol),
                          style: KineticText.mono(
                            size: 12.5,
                            weight: FontWeight.w900,
                            color: k.ink,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Theme Switch Key
                    InkWell(
                      onTap: toggleTheme,
                      child: Container(
                        width: 34,
                        height: 32,
                        decoration: BoxDecoration(
                          color: k.bg,
                          border: Border.all(color: k.softLine, width: 1.5),
                        ),
                        child: Icon(
                          Theme.of(context).brightness == Brightness.dark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          size: 16,
                          color: k.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Active Section Body
              Expanded(
                child: IndexedStack(
                  index: tabIndex,
                  children: _screens,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Phone Layout (iPhone & Android Phone) — Indexed Swiss Mono Footer
    final phoneTabs = [
      ('01', strings.navShortAgenda, strings.navAgenda),
      ('02', strings.navShortClients, strings.navClients),
      ('03', strings.navShortWorkers, strings.navWorkers),
      ('04', strings.navShortCatalog, strings.navCatalog),
      ('05', strings.navShortSettings, strings.navSettings),
    ];

    return Scaffold(
      body: IndexedStack(
        index: tabIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        key: const Key('kinetic_phone_bottombar'),
        decoration: BoxDecoration(
          color: k.panel,
          border: Border(top: BorderSide(color: k.line, width: 2)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 54,
            child: Row(
              children: [
                for (int i = 0; i < phoneTabs.length; i++)
                  Expanded(
                    child: InkWell(
                      onTap: () => selectTab(i),
                      child: Semantics(
                        label: phoneTabs[i].$3,
                        selected: tabIndex == i,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${phoneTabs[i].$1} ${phoneTabs[i].$2}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: KineticText.mono(
                                size: 11,
                                weight: tabIndex == i
                                    ? FontWeight.w900
                                    : FontWeight.w700,
                                color: tabIndex == i ? k.ink : k.muted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: 2.5,
                              width: 28,
                              color: tabIndex == i
                                  ? k.signal
                                  : Colors.transparent,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwissNavTab extends StatelessWidget {
  const _SwissNavTab({
    required this.indexCode,
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final String indexCode;
  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              compact ? '$indexCode ${label.substring(0, label.length >= 3 ? 3 : label.length)}' : '$indexCode $label',
              style: KineticText.mono(
                size: 11.5,
                weight: selected ? FontWeight.w900 : FontWeight.w700,
                color: selected ? k.ink : k.muted,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 3),
            Container(
              height: 2,
              width: selected ? (compact ? 36 : 56) : 0,
              color: k.signal,
            ),
          ],
        ),
      ),
    );
  }
}
