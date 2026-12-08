import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/appointment.dart';
import '../../../providers/salon_providers.dart';
import 'widgets/appointment_detail_panel.dart';
import 'widgets/day_timeline_grid.dart';
import 'widgets/kinetic_occupancy_calendar.dart';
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
    final expandedMonth = ref.watch(calendarMonthExpandedProvider);
    final viewMode = ref.watch(agendaViewModeProvider);
    final phoneStyle = ref.watch(phoneAgendaStyleProvider);
    final workerFilterId = ref.watch(selectedWorkerFilterProvider);
    final selectedApptId = ref.watch(selectedAppointmentIdProvider);
    final draft = ref.watch(bookingDraftProvider);
    final requiredMin = ref.watch(draftDurationMinutesProvider);
    final isTablet = context.isTablet;
    final k = context.k;

    if (data.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final activeWorkers = data.workers.where((w) => w.active).toList();
    final effectiveWorkerFilter = workerFilterId ?? draft.workerId;
    final visibleWorkers = effectiveWorkerFilter != null
        ? data.workers.where((w) => w.id == effectiveWorkerFilter).toList()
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

    // Smart duration-aware gaps driven by Quick-Pad treatment duration!
    final freeGaps = data.findFreeGaps(
      day: selectedDate,
      openHour: settings.openHour,
      closeHour: settings.closeHour,
      workerId: effectiveWorkerFilter,
      minDurationMinutes: requiredMin,
    );

    final nextFittingGap = freeGaps.isEmpty
        ? data.findNextFittingGap(
            fromDay: selectedDate.add(const Duration(days: 1)),
            openHour: settings.openHour,
            closeHour: settings.closeHour,
            minDurationMinutes: requiredMin,
            workerId: effectiveWorkerFilter,
          )
        : null;

    void selectDay(DateTime day) {
      final norm = DateTime(day.year, day.month, day.day);
      ref.read(selectedDateProvider.notifier).state = norm;
      // Keep Quick-Pad cleanly synced without stale slot from a different day
      ref.read(bookingDraftProvider.notifier).state =
          ref.read(bookingDraftProvider).copyWith(clearStagedSlot: true);
    }

    void shiftCalendarPeriod(int direction) {
      if (expandedMonth) {
        selectDay(DateTime(
            selectedDate.year, selectedDate.month + direction, 1));
      } else {
        selectDay(
            selectedDate.add(Duration(days: direction * (isTablet ? 14 : 7))));
      }
    }

    void goToday() {
      final now = DateTime.now();
      selectDay(DateTime(now.year, now.month, now.day));
    }

    void openAppointment(Appointment appointment) {
      if (isTablet) {
        ref.read(selectedAppointmentIdProvider.notifier).state = appointment.id;
      } else {
        showAppointmentDetailModal(context, appointment.id);
      }
    }

    void stageSlot(DateTime slotTime, String? wId) {
      final day = DateTime(slotTime.year, slotTime.month, slotTime.day);
      ref.read(selectedDateProvider.notifier).state = day;
      ref.read(selectedAppointmentIdProvider.notifier).state = null;
      ref.read(bookingDraftProvider.notifier).state =
          ref.read(bookingDraftProvider).copyWith(
                stagedSlot: slotTime,
                workerId: wId,
              );
    }

    void onTapGap(FreeGap gap) {
      if (isTablet) {
        stageSlot(gap.startTime, gap.workerId);
      } else {
        stageSlot(gap.startTime, gap.workerId);
        showQuickBookPadModal(
          context,
          initialSlotTime: gap.startTime,
          initialWorkerId: gap.workerId,
        );
      }
    }

    void jumpToNextFit(FreeGap gap) {
      stageSlot(gap.startTime, gap.workerId);
    }

    void quickAdvance(Appointment a) {
      final next = a.status.nextStatus;
      if (next != null) {
        ref.read(salonProvider.notifier).updateAppointmentStatus(a, next);
      }
    }

    // =========================================================================
    // TABLET LAYOUT — Single Source of Truth:
    //   LEFT 62%  = WHEN (2-Week/Month Occupancy Calendar + Live Smart Gaps)
    //   RIGHT 38% = WHAT & WHO (Lean Quick-Pad driving live availability)
    // =========================================================================
    if (isTablet) {
      final hasSelectedAppt = selectedApptId != null &&
          data.appointments.any((a) => a.id == selectedApptId);

      return Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // LEFT 62%: Occupancy Calendar + View Controls + Schedule Canvas
            Expanded(
              flex: 62,
              child: Column(
                children: [
                  // 2-Week / Expandable Full-Month Occupancy Calendar
                  KineticOccupancyCalendar(
                    selectedDate: selectedDate,
                    expandedMonth: expandedMonth,
                    data: data,
                    openHour: settings.openHour,
                    closeHour: settings.closeHour,
                    requiredDurationMinutes: requiredMin,
                    workerFilterId: effectiveWorkerFilter,
                    strings: strings,
                    isTablet: true,
                    onSelectDate: selectDay,
                    onToggleExpanded: () => ref
                        .read(calendarMonthExpandedProvider.notifier)
                        .state = !expandedMonth,
                    onShiftPeriod: shiftCalendarPeriod,
                    onGoToday: goToday,
                  ),

                  // Stylist Filter + View Mode Bar (Compact single row)
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: k.bg,
                      border: Border(
                          bottom: BorderSide(color: k.softLine, width: 1.5)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _StylistFilterKey(
                                  label: strings.all.toUpperCase(),
                                  selected: workerFilterId == null,
                                  onTap: () => ref
                                      .read(
                                          selectedWorkerFilterProvider.notifier)
                                      .state = null,
                                ),
                                const SizedBox(width: 6),
                                for (final w in activeWorkers) ...[
                                  _StylistFilterKey(
                                    label: w.name.split(' ').first.toUpperCase(),
                                    dotColor: w.color,
                                    selected: workerFilterId == w.id,
                                    onTap: () => ref
                                            .read(selectedWorkerFilterProvider
                                                .notifier)
                                            .state =
                                        workerFilterId == w.id ? null : w.id,
                                  ),
                                  const SizedBox(width: 6),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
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
                          stagedSlot: draft.stagedSlot,
                          stagedWorkerId: draft.workerId,
                          requiredDurationMinutes: requiredMin,
                          nextFittingGap: nextFittingGap,
                          onJumpToNextFit: jumpToNextFit,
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
                          multiStylistColumns: effectiveWorkerFilter == null,
                          selectedAppointmentId: selectedApptId,
                          stagedSlot: draft.stagedSlot,
                          stagedWorkerId: draft.workerId,
                          stagedDurationMinutes: requiredMin,
                          onAppointmentTap: openAppointment,
                          onEmptySlotTap: (slotStart, wId) =>
                              stageSlot(slotStart, wId),
                        ),
                      AgendaViewMode.week => WeekScheduleGrid(
                          selectedDate: selectedDate,
                          data: data,
                          workerFilterId: workerFilterId,
                          currencySymbol: settings.currencySymbol,
                          strings: strings,
                          onSelectDay: (day) {
                            selectDay(day);
                            ref.read(agendaViewModeProvider.notifier).state =
                                AgendaViewMode.matrix;
                          },
                          onTapAppointment: openAppointment,
                          onAddForDay: (day) {
                            stageSlot(
                              DateTime(day.year, day.month, day.day,
                                  settings.openHour, 0),
                              draft.workerId,
                            );
                          },
                        ),
                    },
                  ),
                ],
              ),
            ),

            // Structural 2px Divider
            Container(width: 2, color: k.line),

            // RIGHT 38%: Lean Quick-Pad (What & Who) OR Appointment Inspector
            SizedBox(
              width: context.isWideTablet ? 380 : 300,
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
    // PHONE LAYOUT — One-Thumb Instrument + Collapsible Month Occupancy Strip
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
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 9),
              decoration: BoxDecoration(
                color: k.panel,
                border: Border(bottom: BorderSide(color: k.line, width: 2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${settings.salonName.toUpperCase()} · ${selectedDate.day.toString().padLeft(2, '0')} ${monthShort.toUpperCase()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KineticText.mono(
                            size: 10,
                            weight: FontWeight.w800,
                            color: k.muted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Formatters.time(now),
                          style: KineticText.mono(
                            size: 26,
                            weight: FontWeight.w900,
                            color: k.ink,
                            height: 1.0,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ],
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
                                size: 10,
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
                      const SizedBox(height: 3),
                      Text(
                        '${Formatters.price(dayRevenue, symbol: settings.currencySymbol)} EST.',
                        style: KineticText.mono(
                          size: 11,
                          weight: FontWeight.w900,
                          color: k.ink,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Collapsible Week ↔ Full-Month Occupancy Calendar
            KineticOccupancyCalendar(
              selectedDate: selectedDate,
              expandedMonth: expandedMonth,
              data: data,
              openHour: settings.openHour,
              closeHour: settings.closeHour,
              requiredDurationMinutes: requiredMin,
              workerFilterId: workerFilterId,
              strings: strings,
              isTablet: false,
              onSelectDate: selectDay,
              onToggleExpanded: () => ref
                  .read(calendarMonthExpandedProvider.notifier)
                  .state = !expandedMonth,
              onShiftPeriod: shiftCalendarPeriod,
              onGoToday: goToday,
            ),

            // Stylist Filter Strip
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
              decoration: BoxDecoration(
                color: k.bg,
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
                      stagedSlot: draft.stagedSlot,
                      stagedWorkerId: draft.workerId,
                      stagedDurationMinutes: requiredMin,
                      onAppointmentTap: openAppointment,
                      onEmptySlotTap: (slotStart, wId) {
                        stageSlot(slotStart, wId ?? workerFilterId);
                        showQuickBookPadModal(
                          context,
                          initialSlotTime: slotStart,
                          initialWorkerId: wId ?? workerFilterId,
                        );
                      },
                    )
                  : KineticScheduleMatrix(
                      date: selectedDate,
                      data: data,
                      appointments: dayAppointments,
                      freeGaps: freeGaps,
                      currencySymbol: settings.currencySymbol,
                      strings: strings,
                      selectedAppointmentId: null,
                      stagedSlot: draft.stagedSlot,
                      stagedWorkerId: draft.workerId,
                      requiredDurationMinutes: requiredMin,
                      nextFittingGap: nextFittingGap,
                      onJumpToNextFit: jumpToNextFit,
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
                      onTap: () {
                        final targetGap = freeGaps.isNotEmpty
                            ? freeGaps.first
                            : nextFittingGap;
                        if (targetGap != null) {
                          stageSlot(targetGap.startTime, targetGap.workerId);
                        }
                        showQuickBookPadModal(
                          context,
                          initialSlotTime: targetGap?.startTime,
                          initialWorkerId:
                              workerFilterId ?? targetGap?.workerId,
                        );
                      },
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
                          border: Border.all(color: k.softLine, width: 1.5),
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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
            size: 10.5,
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
              : k.panel,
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
