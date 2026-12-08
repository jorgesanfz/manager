import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/appointment.dart';
import '../../../providers/salon_providers.dart';
import 'widgets/appointment_detail_panel.dart';
import 'widgets/appointment_editor_sheet.dart';
import 'widgets/day_timeline_grid.dart';
import 'widgets/kinetic_schedule_matrix.dart';
import 'widgets/quick_book_pad.dart';
import 'widgets/quick_checkout_sheet.dart';
import 'widgets/week_schedule_grid.dart';

class AgendaScreen extends ConsumerWidget {
  const AgendaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(salonProvider);
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);
    final selectedDate = ref.watch(selectedDateProvider);
    final viewMode = ref.watch(agendaViewModeProvider);
    final phoneStyle = ref.watch(phoneAgendaStyleProvider);
    final workerFilterId = ref.watch(selectedWorkerFilterProvider);
    final selectedApptId = ref.watch(selectedAppointmentIdProvider);
    final isTablet = context.isTablet;
    final k = context.k;

    if (data.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final activeWorkers = data.workers.where((w) => w.active).toList();
    final visibleWorkers = workerFilterId != null
        ? data.workers.where((w) => w.id == workerFilterId).toList()
        : (activeWorkers.isNotEmpty ? activeWorkers : data.workers);

    final dayAppointments = data.appointmentsForDay(selectedDate).where((a) {
      if (workerFilterId != null && a.workerId != workerFilterId) return false;
      return true;
    }).toList();

    final activeDayAppointments =
        dayAppointments.where((a) => a.status.isActive).toList();
    final dayRevenue = activeDayAppointments.fold<double>(
      0,
      (sum, a) => sum + a.totalPrice,
    );

    final freeGaps = data.findFreeGaps(
      day: selectedDate,
      openHour: settings.openHour,
      closeHour: settings.closeHour,
      workerId: workerFilterId,
    );

    void shiftDate(int deltaDays) {
      final step = viewMode == AgendaViewMode.week ? deltaDays * 7 : deltaDays;
      ref.read(selectedDateProvider.notifier).state =
          selectedDate.add(Duration(days: step));
    }

    void goToday() {
      final now = DateTime.now();
      ref.read(selectedDateProvider.notifier).state =
          DateTime(now.year, now.month, now.day);
    }

    Future<void> pickDate() async {
      final picked = await showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: DateTime(2022),
        lastDate: DateTime(2032),
      );
      if (picked != null) {
        ref.read(selectedDateProvider.notifier).state = picked;
      }
    }

    void openAppointment(Appointment appointment) {
      if (isTablet) {
        ref.read(selectedAppointmentIdProvider.notifier).state = appointment.id;
      } else {
        showAppointmentDetailModal(context, appointment.id);
      }
    }

    void onTapGap(FreeGap gap) {
      if (isTablet) {
        // Instantly load slot into the right-hand Quick-Pad!
        ref.read(selectedAppointmentIdProvider.notifier).state = null;
        ref.read(quickPadDraftProvider.notifier).state = QuickPadDraft(
          slotTime: gap.startTime,
          workerId: gap.workerId,
        );
      } else {
        showQuickBookPadModal(
          context,
          initialSlotTime: gap.startTime,
          initialWorkerId: gap.workerId,
        );
      }
    }

    void quickAdvance(Appointment a) {
      final next = a.status.nextStatus;
      if (next != null) {
        ref.read(salonProvider.notifier).updateAppointmentStatus(a, next);
      }
    }

    // =========================================================================
    // TABLET LAYOUT — Asymmetric 62/38 KINETIC MONO Bento Matrix + Quick-Pad
    // =========================================================================
    if (isTablet) {
      final hasSelectedAppt = selectedApptId != null &&
          data.appointments.any((a) => a.id == selectedApptId);
      final isToday = Formatters.isSameDay(selectedDate, DateTime.now());

      return Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // LEFT 62%: Schedule Controls + Matrix / Columns / Week Canvas
            Expanded(
              flex: 62,
              child: Column(
                children: [
                  // Date + View Mode Control Bar
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                    decoration: BoxDecoration(
                      color: k.bg,
                      border:
                          Border(bottom: BorderSide(color: k.softLine, width: 1.5)),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          // Date Navigator
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: k.panel,
                                  border: Border.all(color: k.line, width: 1.5),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => shiftDate(-1),
                                      icon: const Icon(Icons.chevron_left,
                                          size: 18),
                                    ),
                                    InkWell(
                                      onTap: pickDate,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 6),
                                        child: Text(
                                          (viewMode == AgendaViewMode.week
                                                  ? strings.formatMonthYear(
                                                      selectedDate)
                                                  : strings.formatLongDate(
                                                      selectedDate))
                                              .toUpperCase(),
                                          style: KineticText.mono(
                                            size: 12,
                                            weight: FontWeight.w900,
                                            color: k.ink,
                                          ),
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => shiftDate(1),
                                      icon: const Icon(Icons.chevron_right,
                                          size: 18),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: goToday,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 9),
                                  decoration: BoxDecoration(
                                    color: isToday ? k.signal : k.panel,
                                    border: Border.all(
                                      color: isToday ? k.signal : k.line,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    strings.today.toUpperCase(),
                                    style: KineticText.mono(
                                      size: 11,
                                      weight: FontWeight.w900,
                                      color: isToday ? k.onSignal : k.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // View Mode Switcher: MATRIX | GRID | WEEK
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ModeButton(
                                label: strings.timetableMode,
                                active: viewMode == AgendaViewMode.matrix,
                                onTap: () => ref
                                    .read(agendaViewModeProvider.notifier)
                                    .state = AgendaViewMode.matrix,
                              ),
                              _ModeButton(
                                label: strings.gridMode,
                                active: viewMode == AgendaViewMode.grid,
                                onTap: () => ref
                                    .read(agendaViewModeProvider.notifier)
                                    .state = AgendaViewMode.grid,
                              ),
                              _ModeButton(
                                label: strings.weekView.toUpperCase(),
                                active: viewMode == AgendaViewMode.week,
                                onTap: () => ref
                                    .read(agendaViewModeProvider.notifier)
                                    .state = AgendaViewMode.week,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Stylist Filter Bar
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: k.panel,
                      border:
                          Border(bottom: BorderSide(color: k.softLine, width: 1.5)),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _StylistFilterKey(
                            label: strings.all.toUpperCase(),
                            selected: workerFilterId == null,
                            onTap: () => ref
                                .read(selectedWorkerFilterProvider.notifier)
                                .state = null,
                          ),
                          const SizedBox(width: 6),
                          for (final w in activeWorkers) ...[
                            _StylistFilterKey(
                              label: w.name.split(' ').first.toUpperCase(),
                              dotColor: w.color,
                              selected: workerFilterId == w.id,
                              onTap: () => ref
                                  .read(selectedWorkerFilterProvider.notifier)
                                  .state = workerFilterId == w.id ? null : w.id,
                            ),
                            const SizedBox(width: 6),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Schedule Canvas
                  Expanded(
                    child: switch (viewMode) {
                      AgendaViewMode.matrix => KineticScheduleMatrix(
                          date: selectedDate,
                          data: data,
                          appointments: dayAppointments,
                          freeGaps: freeGaps,
                          currencySymbol: settings.currencySymbol,
                          strings: strings,
                          selectedAppointmentId: selectedApptId,
                          onTapAppointment: openAppointment,
                          onTapGap: onTapGap,
                          onQuickAdvance: quickAdvance,
                        ),
                      AgendaViewMode.grid => DayTimelineGrid(
                          date: selectedDate,
                          data: data,
                          appointments: dayAppointments,
                          workers: visibleWorkers,
                          openHour: settings.openHour,
                          closeHour: settings.closeHour,
                          currencySymbol: settings.currencySymbol,
                          strings: strings,
                          multiStylistColumns: workerFilterId == null,
                          selectedAppointmentId: selectedApptId,
                          onAppointmentTap: openAppointment,
                          onEmptySlotTap: (slotStart, wId) {
                            ref
                                .read(selectedAppointmentIdProvider.notifier)
                                .state = null;
                            ref.read(quickPadDraftProvider.notifier).state =
                                QuickPadDraft(
                              slotTime: slotStart,
                              workerId: wId,
                            );
                          },
                        ),
                      AgendaViewMode.week => WeekScheduleGrid(
                          selectedDate: selectedDate,
                          data: data,
                          workerFilterId: workerFilterId,
                          currencySymbol: settings.currencySymbol,
                          strings: strings,
                          onSelectDay: (day) {
                            ref.read(selectedDateProvider.notifier).state = day;
                            ref.read(agendaViewModeProvider.notifier).state =
                                AgendaViewMode.matrix;
                          },
                          onTapAppointment: openAppointment,
                          onAddForDay: (day) {
                            ref.read(selectedDateProvider.notifier).state = day;
                            ref
                                .read(selectedAppointmentIdProvider.notifier)
                                .state = null;
                            ref.read(quickPadDraftProvider.notifier).state =
                                QuickPadDraft(
                              slotTime: DateTime(
                                  day.year, day.month, day.day, 10, 0),
                            );
                          },
                        ),
                    },
                  ),
                ],
              ),
            ),

            // Structural 2px Ink Divider
            Container(width: 2, color: k.line),

            // RIGHT 38%: Always-On 3-Tap Quick-Pad OR Selected Appointment Inspector
            SizedBox(
              width: context.isWideTablet ? 390 : 300,
              child: hasSelectedAppt
                  ? AppointmentDetailPanel(
                      appointmentId: selectedApptId,
                      onClose: () => ref
                          .read(selectedAppointmentIdProvider.notifier)
                          .state = null,
                    )
                  : const QuickBookPad(),
            ),
          ],
        ),
      );
    }

    // =========================================================================
    // PHONE LAYOUT — One-Thumb Instrument (Giant Clock + NOW + Thumb Deck)
    // =========================================================================
    final now = DateTime.now();
    final monthShort = strings.monthFull(selectedDate.month).substring(0, 3);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Giant Swiss Clock & Telemetry Header
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              decoration: BoxDecoration(
                color: k.panel,
                border: Border(bottom: BorderSide(color: k.line, width: 2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: pickDate,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${settings.salonName.toUpperCase()} · ${selectedDate.day.toString().padLeft(2, '0')} ${monthShort.toUpperCase()}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KineticText.mono(
                              size: 10.5,
                              weight: FontWeight.w800,
                              color: k.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            Formatters.time(now),
                            style: KineticText.mono(
                              size: 28,
                              weight: FontWeight.w900,
                              color: k.ink,
                              height: 1.0,
                              letterSpacing: -0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            color: k.signal,
                            child: Text(
                              '${activeDayAppointments.length} ${strings.navAgenda.toUpperCase()}',
                              style: KineticText.mono(
                                size: 10.5,
                                weight: FontWeight.w900,
                                color: k.onSignal,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () {
                              ref
                                  .read(phoneAgendaStyleProvider.notifier)
                                  .state = phoneStyle == PhoneAgendaStyle.list
                                  ? PhoneAgendaStyle.timeline
                                  : PhoneAgendaStyle.list;
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                border:
                                    Border.all(color: k.softLine, width: 1.2),
                              ),
                              child: Icon(
                                phoneStyle == PhoneAgendaStyle.list
                                    ? Icons.view_timeline_outlined
                                    : Icons.view_agenda_outlined,
                                size: 15,
                                color: k.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${Formatters.price(dayRevenue, symbol: settings.currencySymbol)} EST.',
                        style: KineticText.mono(
                          size: 11.5,
                          weight: FontWeight.w900,
                          color: k.ink,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Compact Week Date Strip
            _KineticWeekStrip(
              selectedDate: selectedDate,
              data: data,
              strings: strings,
              onSelectDate: (d) =>
                  ref.read(selectedDateProvider.notifier).state = d,
            ),

            // Stylist Filter Strip
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              decoration: BoxDecoration(
                border:
                    Border(bottom: BorderSide(color: k.softLine, width: 1.2)),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _StylistFilterKey(
                      label: strings.all.toUpperCase(),
                      selected: workerFilterId == null,
                      onTap: () => ref
                          .read(selectedWorkerFilterProvider.notifier)
                          .state = null,
                    ),
                    const SizedBox(width: 6),
                    for (final w in activeWorkers) ...[
                      _StylistFilterKey(
                        label: w.name.split(' ').first.toUpperCase(),
                        dotColor: w.color,
                        selected: workerFilterId == w.id,
                        onTap: () => ref
                            .read(selectedWorkerFilterProvider.notifier)
                            .state = workerFilterId == w.id ? null : w.id,
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
            ),

            // Main Feed (Kinetic Matrix or Timeline)
            Expanded(
              child: phoneStyle == PhoneAgendaStyle.timeline
                  ? DayTimelineGrid(
                      date: selectedDate,
                      data: data,
                      appointments: dayAppointments,
                      workers: visibleWorkers,
                      openHour: settings.openHour,
                      closeHour: settings.closeHour,
                      currencySymbol: settings.currencySymbol,
                      strings: strings,
                      multiStylistColumns: false,
                      selectedAppointmentId: null,
                      onAppointmentTap: openAppointment,
                      onEmptySlotTap: (slotStart, wId) =>
                          showAppointmentEditorModal(
                        context,
                        initialStartTime: slotStart,
                        initialWorkerId: wId ?? workerFilterId,
                      ),
                    )
                  : KineticScheduleMatrix(
                      date: selectedDate,
                      data: data,
                      appointments: dayAppointments,
                      freeGaps: freeGaps,
                      currencySymbol: settings.currencySymbol,
                      strings: strings,
                      selectedAppointmentId: null,
                      onTapAppointment: openAppointment,
                      onTapGap: onTapGap,
                      onQuickAdvance: quickAdvance,
                      isPhone: true,
                    ),
            ),

            // Pinned Hardware Thumb-Zone Action Deck
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              decoration: BoxDecoration(
                color: k.panel,
                border: Border(top: BorderSide(color: k.line, width: 1.5)),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: InkWell(
                      onTap: () => showQuickBookPadModal(
                        context,
                        initialSlotTime:
                            freeGaps.isNotEmpty ? freeGaps.first.startTime : null,
                        initialWorkerId: workerFilterId ??
                            (freeGaps.isNotEmpty
                                ? freeGaps.first.workerId
                                : null),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        color: k.signal,
                        alignment: Alignment.center,
                        child: Text(
                          '+ ${strings.quickBook}',
                          style: KineticText.mono(
                            size: 12,
                            weight: FontWeight.w900,
                            color: k.onSignal,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 4,
                    child: InkWell(
                      onTap: () =>
                          showQuickCheckoutModal(context, selectedDate),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          color: k.bg,
                          border: Border.all(color: k.line, width: 1.5),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${strings.cashRegister} · ${Formatters.price(dayRevenue, symbol: settings.currencySymbol)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KineticText.mono(
                            size: 11.5,
                            weight: FontWeight.w900,
                            color: k.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: active ? k.signal : k.panel,
          border: Border.all(
            color: active ? k.signal : k.softLine,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: KineticText.mono(
            size: 11,
            weight: FontWeight.w900,
            color: active ? k.onSignal : k.ink,
          ),
        ),
      ),
    );
  }
}

class _StylistFilterKey extends StatelessWidget {
  const _StylistFilterKey({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? k.signal.withValues(alpha: isDark ? 0.24 : 0.14)
              : k.bg,
          border: Border.all(
            color: selected ? k.signal : k.softLine,
            width: selected ? 1.8 : 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 7,
                height: 7,
                color: selected ? k.signal : dotColor,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: KineticText.mono(
                size: 11,
                weight: FontWeight.w900,
                color: selected ? k.signal : k.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KineticWeekStrip extends StatelessWidget {
  const _KineticWeekStrip({
    required this.selectedDate,
    required this.data,
    required this.strings,
    required this.onSelectDate,
  });

  final DateTime selectedDate;
  final SalonDataState data;
  final AppStrings strings;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final weekStart = Formatters.startOfWeek(selectedDate);
    final today = DateTime.now();

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      child: Row(
        children: List.generate(7, (i) {
          final day = weekStart.add(Duration(days: i));
          final isSelected = Formatters.isSameDay(day, selectedDate);
          final isToday = Formatters.isSameDay(day, today);
          final hasBookings =
              data.appointmentsForDay(day).any((a) => a.status.isActive);

          return Expanded(
            child: GestureDetector(
              onTap: () => onSelectDate(day),
              child: Container(
                margin: EdgeInsets.only(right: i == 6 ? 0 : 4),
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? k.signal
                      : (isToday
                          ? k.signal.withValues(alpha: isDark ? 0.16 : 0.09)
                          : k.panel),
                  border: Border.all(
                    color: isSelected
                        ? k.signal
                        : (isToday
                            ? k.signal.withValues(alpha: 0.65)
                            : k.softLine),
                    width: isToday || isSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strings.weekdayShort(day.weekday).toUpperCase(),
                      style: KineticText.mono(
                        size: 9.5,
                        weight: FontWeight.w800,
                        color: isSelected
                            ? k.onSignal.withValues(alpha: 0.85)
                            : (isToday ? k.signal : k.muted),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      day.day.toString().padLeft(2, '0'),
                      style: KineticText.mono(
                        size: 13.5,
                        weight: FontWeight.w900,
                        color: isSelected
                            ? k.onSignal
                            : (isToday ? k.signal : k.ink),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      width: 12,
                      height: 2,
                      color: hasBookings
                          ? (isSelected ? k.onSignal : k.signal)
                          : Colors.transparent,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
