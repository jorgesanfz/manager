import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/salon_ui_widgets.dart';
import '../../../data/models/appointment.dart';
import '../../../providers/salon_providers.dart';
import 'widgets/appointment_detail_panel.dart';
import 'widgets/appointment_editor_sheet.dart';
import 'widgets/day_timeline_grid.dart';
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
    final isWideTablet = context.isWideTablet;
    final scheme = Theme.of(context).colorScheme;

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

    void openAppointment(Appointment appointment) {
      if (isWideTablet) {
        ref.read(selectedAppointmentIdProvider.notifier).state = appointment.id;
      } else {
        showAppointmentDetailModal(context, appointment.id);
      }
    }

    void openNewBooking({DateTime? startTime, String? workerId}) {
      showAppointmentEditorModal(
        context,
        initialStartTime: startTime,
        initialWorkerId: workerId ?? workerFilterId,
      );
    }

    if (data.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final calendarBoard = Container(
      margin: EdgeInsets.fromLTRB(
        isTablet ? 16 : 0,
        0,
        isTablet ? (isWideTablet ? 0 : 16) : 0,
        isTablet ? 16 : 0,
      ),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: isTablet ? BorderRadius.circular(20) : BorderRadius.zero,
        border: isTablet
            ? Border.all(color: scheme.outlineVariant)
            : Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      clipBehavior: Clip.antiAlias,
      child: viewMode == AgendaViewMode.week
          ? WeekScheduleGrid(
              selectedDate: selectedDate,
              data: data,
              workerFilterId: workerFilterId,
              currencySymbol: settings.currencySymbol,
              strings: strings,
              onSelectDay: (day) {
                ref.read(selectedDateProvider.notifier).state = day;
                ref.read(agendaViewModeProvider.notifier).state =
                    AgendaViewMode.day;
              },
              onTapAppointment: openAppointment,
              onAddForDay: (day) => openNewBooking(
                startTime: DateTime(day.year, day.month, day.day, 10, 0),
              ),
            )
          : (!isTablet && phoneStyle == PhoneAgendaStyle.list)
              ? _PhoneAgendaListView(
                  appointments: dayAppointments,
                  data: data,
                  currencySymbol: settings.currencySymbol,
                  strings: strings,
                  onTapAppointment: openAppointment,
                  onNewBooking: () => openNewBooking(),
                )
              : DayTimelineGrid(
                  date: selectedDate,
                  data: data,
                  appointments: dayAppointments,
                  workers: visibleWorkers,
                  openHour: settings.openHour,
                  closeHour: settings.closeHour,
                  currencySymbol: settings.currencySymbol,
                  strings: strings,
                  multiStylistColumns: isTablet && workerFilterId == null,
                  selectedAppointmentId: isWideTablet ? selectedApptId : null,
                  onAppointmentTap: openAppointment,
                  onEmptySlotTap: (slotStart, workerId) => openNewBooking(
                    startTime: slotStart,
                    workerId: workerId,
                  ),
                ),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Agenda Header Bar
            _AgendaTopBar(
              salonName: settings.salonName,
              selectedDate: selectedDate,
              viewMode: viewMode,
              phoneStyle: phoneStyle,
              isTablet: isTablet,
              strings: strings,
              onPrev: () => shiftDate(-1),
              onNext: () => shiftDate(1),
              onToday: goToday,
              onViewModeChanged: (m) =>
                  ref.read(agendaViewModeProvider.notifier).state = m,
              onPhoneStyleChanged: (s) =>
                  ref.read(phoneAgendaStyleProvider.notifier).state = s,
              onPickDate: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2022),
                  lastDate: DateTime(2032),
                );
                if (picked != null) {
                  ref.read(selectedDateProvider.notifier).state = picked;
                }
              },
              onNewBooking: () => openNewBooking(),
            ),

            // Phone compact week date strip
            if (!isTablet && viewMode == AgendaViewMode.day)
              _CompactWeekStrip(
                selectedDate: selectedDate,
                data: data,
                strings: strings,
                onSelectDate: (d) =>
                    ref.read(selectedDateProvider.notifier).state = d,
              ),

            // Stylist Filter Strip (+ KPI summary pills on medium tablet)
            _StylistFilterBar(
              workers: activeWorkers.isNotEmpty ? activeWorkers : data.workers,
              selectedWorkerId: workerFilterId,
              strings: strings,
              isTablet: isTablet,
              dayBookingsCount: activeDayAppointments.length,
              dayRevenue: dayRevenue,
              currencySymbol: settings.currencySymbol,
              showInlineKpis: isTablet && !isWideTablet,
              onSelectWorker: (id) =>
                  ref.read(selectedWorkerFilterProvider.notifier).state = id,
            ),

            // Main Calendar + Wide Tablet Right Inspector Panel
            Expanded(
              child: isWideTablet
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 7, child: calendarBoard),
                        const SizedBox(width: 14),
                        SizedBox(
                          width: 340,
                          child: _WideTabletSidePanel(
                            selectedDate: selectedDate,
                            dayAppointments: dayAppointments,
                            activeDayCount: activeDayAppointments.length,
                            dayRevenue: dayRevenue,
                            activeWorkersCount: activeWorkers.length,
                            selectedAppointmentId: selectedApptId,
                            data: data,
                            currencySymbol: settings.currencySymbol,
                            strings: strings,
                            onSelectAppointment: (id) => ref
                                .read(selectedAppointmentIdProvider.notifier)
                                .state = id,
                            onNewBooking: () => openNewBooking(),
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                    )
                  : calendarBoard,
            ),
          ],
        ),
      ),
      floatingActionButton: isTablet
          ? null
          : FloatingActionButton.extended(
              onPressed: () => openNewBooking(),
              icon: const Icon(Icons.add),
              label: Text(strings.newAppointment),
            ),
    );
  }
}

class _AgendaTopBar extends StatelessWidget {
  const _AgendaTopBar({
    required this.salonName,
    required this.selectedDate,
    required this.viewMode,
    required this.phoneStyle,
    required this.isTablet,
    required this.strings,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
    required this.onViewModeChanged,
    required this.onPhoneStyleChanged,
    required this.onPickDate,
    required this.onNewBooking,
  });

  final String salonName;
  final DateTime selectedDate;
  final AgendaViewMode viewMode;
  final PhoneAgendaStyle phoneStyle;
  final bool isTablet;
  final AppStrings strings;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final ValueChanged<AgendaViewMode> onViewModeChanged;
  final ValueChanged<PhoneAgendaStyle> onPhoneStyleChanged;
  final VoidCallback onPickDate;
  final VoidCallback onNewBooking;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isToday = Formatters.isSameDay(selectedDate, DateTime.now());

    if (!isTablet) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 4),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: onPickDate,
                borderRadius: BorderRadius.circular(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      salonName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            viewMode == AgendaViewMode.day
                                ? strings.formatLongDate(selectedDate)
                                : strings.formatMonthYear(selectedDate),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (!isToday)
              TextButton(
                onPressed: onToday,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Text(strings.today),
              ),
            if (viewMode == AgendaViewMode.day)
              IconButton(
                tooltip: phoneStyle == PhoneAgendaStyle.timeline
                    ? strings.listView
                    : strings.timelineView,
                onPressed: () => onPhoneStyleChanged(
                  phoneStyle == PhoneAgendaStyle.timeline
                      ? PhoneAgendaStyle.list
                      : PhoneAgendaStyle.timeline,
                ),
                icon: Icon(
                  phoneStyle == PhoneAgendaStyle.timeline
                      ? Icons.view_agenda_outlined
                      : Icons.view_timeline_outlined,
                  size: 21,
                ),
              ),
            IconButton(
              tooltip: viewMode == AgendaViewMode.day
                  ? strings.weekView
                  : strings.dayView,
              onPressed: () => onViewModeChanged(
                viewMode == AgendaViewMode.day
                    ? AgendaViewMode.week
                    : AgendaViewMode.day,
              ),
              icon: Icon(
                viewMode == AgendaViewMode.day
                    ? Icons.calendar_view_week_outlined
                    : Icons.calendar_view_day_outlined,
                size: 21,
              ),
            ),
          ],
        ),
      );
    }

    // Tablet Header Bar
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Date navigation controls
              Container(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: onPrev,
                      icon: const Icon(Icons.chevron_left_rounded),
                      visualDensity: VisualDensity.compact,
                    ),
                    InkWell(
                      onTap: onPickDate,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.calendar_today_outlined,
                                size: 15, color: scheme.primary),
                            const SizedBox(width: 7),
                            Text(
                              viewMode == AgendaViewMode.day
                                  ? strings.formatLongDate(selectedDate)
                                  : strings.formatMonthYear(selectedDate),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onNext,
                      icon: const Icon(Icons.chevron_right_rounded),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: onToday,
                style: OutlinedButton.styleFrom(
                  backgroundColor: isToday ? scheme.primaryContainer : null,
                  foregroundColor: isToday ? scheme.onPrimaryContainer : null,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                child: Text(strings.today),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<AgendaViewMode>(
                segments: [
                  ButtonSegment(
                    value: AgendaViewMode.day,
                    label: Text(strings.dayView),
                    icon: const Icon(Icons.view_column_outlined, size: 17),
                  ),
                  ButtonSegment(
                    value: AgendaViewMode.week,
                    label: Text(strings.weekView),
                    icon: const Icon(Icons.calendar_view_week_outlined,
                        size: 17),
                  ),
                ],
                selected: {viewMode},
                onSelectionChanged: (set) => onViewModeChanged(set.first),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                onPressed: onNewBooking,
                icon: const Icon(Icons.add, size: 18),
                label: Text(strings.newAppointment),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}

class _CompactWeekStrip extends StatelessWidget {
  const _CompactWeekStrip({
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
    final scheme = Theme.of(context).colorScheme;
    final weekStart = Formatters.startOfWeek(selectedDate);
    final today = DateTime.now();

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
      child: Row(
        children: List.generate(7, (i) {
          final day = weekStart.add(Duration(days: i));
          final isSelected = Formatters.isSameDay(day, selectedDate);
          final isToday = Formatters.isSameDay(day, today);
          final hasBookings = data
              .appointmentsForDay(day)
              .any((a) => a.status.isActive);

          return Expanded(
            child: GestureDetector(
              onTap: () => onSelectDate(day),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected
                      ? scheme.primary
                      : (isToday
                          ? scheme.primaryContainer.withValues(alpha: 0.55)
                          : Colors.transparent),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strings.weekdayShort(day.weekday),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? scheme.onPrimary.withValues(alpha: 0.85)
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${day.day}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: isSelected
                            ? scheme.onPrimary
                            : (isToday ? scheme.primary : scheme.onSurface),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hasBookings
                            ? (isSelected ? scheme.onPrimary : scheme.secondary)
                            : Colors.transparent,
                      ),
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

class _StylistFilterBar extends StatelessWidget {
  const _StylistFilterBar({
    required this.workers,
    required this.selectedWorkerId,
    required this.strings,
    required this.isTablet,
    required this.dayBookingsCount,
    required this.dayRevenue,
    required this.currencySymbol,
    required this.showInlineKpis,
    required this.onSelectWorker,
  });

  final List workers;
  final String? selectedWorkerId;
  final AppStrings strings;
  final bool isTablet;
  final int dayBookingsCount;
  final double dayRevenue;
  final String currencySymbol;
  final bool showInlineKpis;
  final ValueChanged<String?> onSelectWorker;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(isTablet ? 16 : 12, 2, isTablet ? 16 : 12, 10),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    selected: selectedWorkerId == null,
                    showCheckmark: false,
                    label: Text(strings.all),
                    onSelected: (_) => onSelectWorker(null),
                  ),
                  const SizedBox(width: 8),
                  for (final w in workers) ...[
                    FilterChip(
                      selected: selectedWorkerId == w.id,
                      showCheckmark: false,
                      avatar: CircleAvatar(
                        backgroundColor: w.color,
                        radius: 9,
                        child: Text(
                          w.initials,
                          style: const TextStyle(
                              fontSize: 8.5, color: Colors.white),
                        ),
                      ),
                      label: Text(w.name.split(' ').first),
                      selectedColor: w.color.withValues(alpha: 0.2),
                      side: BorderSide(
                        color: selectedWorkerId == w.id
                            ? w.color
                            : scheme.outlineVariant,
                      ),
                      onSelected: (_) => onSelectWorker(
                          selectedWorkerId == w.id ? null : w.id),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          if (showInlineKpis) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(Icons.event_available_outlined,
                      size: 16, color: scheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    '$dayBookingsCount',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(width: 12),
                  Icon(Icons.payments_outlined,
                      size: 16, color: scheme.secondary),
                  const SizedBox(width: 5),
                  Text(
                    Formatters.price(dayRevenue, symbol: currencySymbol),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PhoneAgendaListView extends StatelessWidget {
  const _PhoneAgendaListView({
    required this.appointments,
    required this.data,
    required this.currencySymbol,
    required this.strings,
    required this.onTapAppointment,
    required this.onNewBooking,
  });

  final List<Appointment> appointments;
  final SalonDataState data;
  final String currencySymbol;
  final AppStrings strings;
  final ValueChanged<Appointment> onTapAppointment;
  final VoidCallback onNewBooking;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (appointments.isEmpty) {
      return EmptyStateCard(
        icon: Icons.event_available_outlined,
        title: strings.noAppointmentsDay,
        subtitle: strings.tapToBookHint,
        action: FilledButton.icon(
          onPressed: onNewBooking,
          icon: const Icon(Icons.add),
          label: Text(strings.newAppointment),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      itemCount: appointments.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final a = appointments[index];
        final client = data.clientById(a.clientId);
        final worker = data.workerById(a.workerId);
        final accent = worker?.color ?? scheme.primary;
        final isCancelled = !a.status.isActive;

        return Card(
          child: InkWell(
            onTap: () => onTapAppointment(a),
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  SizedBox(
                    width: 54,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Formatters.time(a.startTime),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          Formatters.duration(a.durationMinutes),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 4,
                    height: 46,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: isCancelled ? scheme.outline : accent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          client?.fullName ?? a.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            decoration:
                                isCancelled ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${a.title}${worker != null ? ' · ${worker.name.split(' ').first}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        StatusBadge(
                          status: a.status,
                          strings: strings,
                          compact: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    Formatters.price(a.totalPrice, symbol: currencySymbol),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WideTabletSidePanel extends StatelessWidget {
  const _WideTabletSidePanel({
    required this.selectedDate,
    required this.dayAppointments,
    required this.activeDayCount,
    required this.dayRevenue,
    required this.activeWorkersCount,
    required this.selectedAppointmentId,
    required this.data,
    required this.currencySymbol,
    required this.strings,
    required this.onSelectAppointment,
    required this.onNewBooking,
  });

  final DateTime selectedDate;
  final List<Appointment> dayAppointments;
  final int activeDayCount;
  final double dayRevenue;
  final int activeWorkersCount;
  final String? selectedAppointmentId;
  final SalonDataState data;
  final String currencySymbol;
  final AppStrings strings;
  final ValueChanged<String?> onSelectAppointment;
  final VoidCallback onNewBooking;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasSelection = selectedAppointmentId != null &&
        data.appointments.any((a) => a.id == selectedAppointmentId);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          // Top KPIs Grid
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: strings.bookingsCount,
                  value: '$activeDayCount',
                  icon: Icons.event_available_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MetricTile(
                  label: strings.estimatedRevenue,
                  value: Formatters.price(dayRevenue, symbol: currencySymbol),
                  icon: Icons.payments_outlined,
                  accent: scheme.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Contextual Inspector OR Day Overview Card
          Expanded(
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: hasSelection
                  ? AppointmentDetailPanel(
                      appointmentId: selectedAppointmentId!,
                      onClose: () => onSelectAppointment(null),
                    )
                  : CustomPaint(
                      painter: BotanicalAccentPainter(color: scheme.primary),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    strings.upcomingToday,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                Text(
                                  '$activeDayCount',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: scheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          Expanded(
                            child: dayAppointments.isEmpty
                                ? EmptyStateCard(
                                    icon: Icons.spa_outlined,
                                    title: strings.noAppointmentsDay,
                                    subtitle: strings.tapToBookHint,
                                  )
                                : ListView.separated(
                                    padding: const EdgeInsets.all(12),
                                    itemCount: dayAppointments.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 8),
                                    itemBuilder: (context, index) {
                                      final a = dayAppointments[index];
                                      final client =
                                          data.clientById(a.clientId);
                                      final worker =
                                          data.workerById(a.workerId);
                                      final accent =
                                          worker?.color ?? scheme.primary;
                                      return InkWell(
                                        onTap: () => onSelectAppointment(a.id),
                                        borderRadius: BorderRadius.circular(14),
                                        child: Container(
                                          padding: const EdgeInsets.all(11),
                                          decoration: BoxDecoration(
                                            color: scheme.surfaceContainerLow,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border.all(
                                                color: scheme.outlineVariant),
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 4,
                                                height: 36,
                                                decoration: BoxDecoration(
                                                  color: accent,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      client?.fullName ??
                                                          a.title,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: 13.5,
                                                      ),
                                                    ),
                                                    Text(
                                                      '${Formatters.time(a.startTime)} · ${a.title}',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 11.5,
                                                        color: scheme
                                                            .onSurfaceVariant,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                Formatters.price(
                                                  a.totalPrice,
                                                  symbol: currencySymbol,
                                                ),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 12.5,
                                                  color: scheme.primary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
