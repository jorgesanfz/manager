import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/salon_service.dart';
import '../../../providers/salon_providers.dart';
import '../../clients/widgets/client_editor_modal.dart';

Future<Appointment?> showQuickBookPadModal(
  BuildContext context, {
  DateTime? initialSlotTime,
  String? initialWorkerId,
}) {
  return showAdaptiveModal<Appointment>(
    context: context,
    maxDialogWidth: 520,
    builder: (ctx) => QuickBookPad(
      isModal: true,
      initialSlotTime: initialSlotTime,
      initialWorkerId: initialWorkerId,
    ),
  );
}

/// Zero-redundancy Reservation Zone (WHAT & WHO only).
/// - Calendar owns WHEN (Date + Hour).
/// - Quick-Pad owns WHAT (Treatments) & WHO (Stylist + Client).
/// Selecting treatments or a stylist immediately updates the Calendar's
/// occupancy dots and fitting open-slot highlights in real time!
class QuickBookPad extends ConsumerStatefulWidget {
  const QuickBookPad({
    super.key,
    this.isModal = false,
    this.initialSlotTime,
    this.initialWorkerId,
  });

  final bool isModal;
  final DateTime? initialSlotTime;
  final String? initialWorkerId;

  @override
  ConsumerState<QuickBookPad> createState() => _QuickBookPadState();
}

class _QuickBookPadState extends ConsumerState<QuickBookPad> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final data = ref.read(salonProvider);
      final current = ref.read(bookingDraftProvider);
      var next = current;

      if (widget.initialSlotTime != null) {
        next = next.copyWith(stagedSlot: widget.initialSlotTime);
      }
      if (widget.initialWorkerId != null) {
        next = next.copyWith(workerId: widget.initialWorkerId);
      }
      if (next.serviceIds.isEmpty && data.services.isNotEmpty) {
        next = next.copyWith(serviceIds: {data.services.first.id});
      }
      if (next.clientId == null && data.clients.isNotEmpty) {
        next = next.copyWith(clientId: data.clients.first.id);
      }
      ref.read(bookingDraftProvider.notifier).state = next;
    });
  }

  String _shortCode(SalonService s) {
    final firstWord = s.name.trim().split(RegExp(r'\s+')).first.toUpperCase();
    return firstWord.length > 6 ? firstWord.substring(0, 6) : firstWord;
  }

  Future<void> _quickCreateClient() async {
    final created = await showClientEditorModal(context);
    if (created != null && mounted) {
      final draft = ref.read(bookingDraftProvider);
      ref.read(bookingDraftProvider.notifier).state =
          draft.copyWith(clientId: created.id);
    }
  }

  Future<void> _pickFallbackTimeOnPhone(DateTime currentSlot) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: currentSlot.hour, minute: currentSlot.minute),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      final updated = DateTime(
        currentSlot.year,
        currentSlot.month,
        currentSlot.day,
        picked.hour,
        picked.minute,
      );
      ref.read(bookingDraftProvider.notifier).state =
          ref.read(bookingDraftProvider).copyWith(stagedSlot: updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(salonProvider);
    final settings = ref.watch(settingsProvider);
    final selectedDate = ref.watch(selectedDateProvider);
    final draft = ref.watch(bookingDraftProvider);
    final strings = AppStrings(settings.languageCode);
    final k = context.k;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final activeWorkers = data.workers.where((w) => w.active).toList();
    final workers = activeWorkers.isNotEmpty ? activeWorkers : data.workers;
    final activeServices = data.services.where((s) => s.active).toList();

    final effectiveServiceIds = draft.serviceIds.isNotEmpty
        ? draft.serviceIds
        : (activeServices.isNotEmpty ? {activeServices.first.id} : <String>{});

    final pickedServices = activeServices
        .where((s) => effectiveServiceIds.contains(s.id))
        .toList();
    final sumPrice =
        pickedServices.fold<double>(0, (sum, s) => sum + s.price);
    final sumMin = pickedServices.isEmpty
        ? 30
        : pickedServices.fold<int>(0, (sum, s) => sum + s.durationMinutes);

    final effectiveClientId =
        draft.clientId != null && data.clients.any((c) => c.id == draft.clientId)
            ? draft.clientId
            : (data.clients.isNotEmpty ? data.clients.first.id : null);

    // Resolve the calendar-driven slot:
    // 1. If user clicked a specific gap/hour on the Calendar for this day, use it!
    // 2. Otherwise auto-preview the first fitting open gap on selectedDate!
    final dayFittingGaps = data.findFreeGaps(
      day: selectedDate,
      openHour: settings.openHour,
      closeHour: settings.closeHour,
      workerId: draft.workerId,
      minDurationMinutes: sumMin,
    );

    final stagedIsOnSelectedDay = draft.stagedSlot != null &&
        Formatters.isSameDay(draft.stagedSlot!, selectedDate);
    final resolvedStart = stagedIsOnSelectedDay
        ? draft.stagedSlot!
        : (dayFittingGaps.isNotEmpty
            ? dayFittingGaps.first.startTime
            : DateTime(selectedDate.year, selectedDate.month, selectedDate.day,
                settings.openHour, 0));

    final resolvedWorkerId = draft.workerId ??
        (dayFittingGaps.isNotEmpty
            ? dayFittingGaps.first.workerId
            : (workers.isNotEmpty ? workers.first.id : null));
    final chosenWorker =
        resolvedWorkerId != null ? data.workerById(resolvedWorkerId) : null;

    final monthShort =
        strings.monthFull(resolvedStart.month).substring(0, 3).toUpperCase();

    void toggleService(String id) {
      final nextSet = Set<String>.from(effectiveServiceIds);
      if (nextSet.contains(id)) {
        if (nextSet.length > 1) nextSet.remove(id);
      } else {
        nextSet.add(id);
      }
      ref.read(bookingDraftProvider.notifier).state =
          draft.copyWith(serviceIds: nextSet);
    }

    void selectStylist(String? id) {
      if (id == null) {
        ref.read(bookingDraftProvider.notifier).state =
            draft.copyWith(clearWorkerId: true, clearStagedSlot: true);
      } else {
        ref.read(bookingDraftProvider.notifier).state =
            draft.copyWith(workerId: id, clearStagedSlot: true);
      }
    }

    Future<void> book() async {
      if (resolvedWorkerId == null || effectiveClientId == null) return;

      final title = pickedServices.isNotEmpty
          ? pickedServices.map((s) => s.name).join(' + ')
          : strings.navAgenda;

      final candidate = Appointment(
        id: const Uuid().v4(),
        clientId: effectiveClientId,
        workerId: resolvedWorkerId,
        startTime: resolvedStart,
        durationMinutes: sumMin,
        title: title,
        serviceIds: pickedServices.map((s) => s.id).toList(),
        totalPrice: sumPrice,
        status: AppointmentStatus.confirmed,
      );

      final conflict = data.findConflict(candidate);
      if (conflict != null && mounted) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(strings.status.toUpperCase()),
            content: Text(strings.conflictWarning),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(strings.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(strings.saveAnyway),
              ),
            ],
          ),
        );
        if (proceed != true) return;
      }

      await ref.read(salonProvider.notifier).saveAppointment(candidate);

      if (!mounted) return;
      ref.read(bookingDraftProvider.notifier).state =
          ref.read(bookingDraftProvider).copyWith(clearStagedSlot: true);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${strings.bookedFeedback.toUpperCase()} · ${Formatters.time(candidate.startTime)} · ${Formatters.price(candidate.totalPrice, symbol: settings.currencySymbol)}',
          ),
        ),
      );

      if (widget.isModal) {
        Navigator.of(context).pop(candidate);
      }
    }

    return Container(
      color: k.panel,
      child: Column(
        mainAxisSize: widget.isModal ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            decoration: BoxDecoration(
              color: k.signal.withValues(alpha: isDark ? 0.16 : 0.08),
              border: Border(
                bottom: BorderSide(
                  color: k.signal.withValues(alpha: 0.4),
                  width: 1.5,
                ),
              ),
            ),
            child: Row(
              children: [
                Container(width: 4, height: 22, color: k.signal),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    strings.quickPadTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KineticText.mono(
                      size: 11.5,
                      weight: FontWeight.w900,
                      color: k.ink,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                if (widget.isModal)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, size: 19, color: k.ink),
                  ),
              ],
            ),
          ),

          // Read-Only Staged Slot Mirror Bar (Driven by the Calendar!)
          InkWell(
            onTap: widget.isModal
                ? () => _pickFallbackTimeOnPhone(resolvedStart)
                : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: k.bg,
                border:
                    Border(bottom: BorderSide(color: k.softLine, width: 1.5)),
              ),
              child: Row(
                children: [
                  Icon(Icons.event_available, size: 16, color: k.signal),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${strings.weekdayShort(resolvedStart.weekday).toUpperCase()} ${resolvedStart.day.toString().padLeft(2, '0')} $monthShort · ${Formatters.timeRange(resolvedStart, sumMin)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KineticText.mono(
                            size: 12,
                            weight: FontWeight.w900,
                            color: k.ink,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          stagedIsOnSelectedDay
                              ? '${strings.selectedSlotTag} · ${chosenWorker?.name.split(' ').first ?? ''}'
                              : strings.stagedSlotHint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: stagedIsOnSelectedDay ? k.signal : k.muted,
                            fontWeight: stagedIsOnSelectedDay
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.isModal)
                    Icon(Icons.schedule, size: 16, color: k.signal),
                ],
              ),
            ),
          ),

          // Body: ONLY What & Who (Treatments, Stylist, Client — Zero Duplicate Calendar!)
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 01 · TREATMENTS (Directly drives duration-fit on Calendar!)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '01 · ${strings.treatmentsLabel}',
                        style: KineticText.mono(
                          size: 10.5,
                          weight: FontWeight.w900,
                          color: k.signal,
                          letterSpacing: 0.6,
                        ),
                      ),
                      Text(
                        Formatters.duration(sumMin).toUpperCase(),
                        style: KineticText.mono(
                          size: 10.5,
                          weight: FontWeight.w800,
                          color: k.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 7.0;
                      final tileW = (constraints.maxWidth - gap) / 2;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: activeServices.map((s) {
                          final on = effectiveServiceIds.contains(s.id);
                          return SizedBox(
                            width: tileW,
                            child: InkWell(
                              key: Key('pad_svc_${s.id}'),
                              onTap: () => toggleService(s.id),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 110),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: on ? k.signal : k.bg,
                                  border: Border.all(
                                    color: on ? k.signal : k.softLine,
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            _shortCode(s),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: KineticText.mono(
                                              size: 12,
                                              weight: FontWeight.w900,
                                              color: on ? k.onSignal : k.ink,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          Formatters.price(s.price,
                                              symbol: settings.currencySymbol),
                                          style: KineticText.mono(
                                            size: 12,
                                            weight: FontWeight.w900,
                                            color: on ? k.onSignal : k.signal,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${s.name} · ${s.durationMinutes}m',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: on
                                            ? k.onSignal.withValues(alpha: 0.85)
                                            : k.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // 02 · STYLIST (Filters live gaps on the calendar too!)
                  Text(
                    '02 · ${strings.selectStylist.toUpperCase()}',
                    style: KineticText.mono(
                      size: 10.5,
                      weight: FontWeight.w900,
                      color: k.signal,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _PadStylistKey(
                        label: strings.anyStylist,
                        selected: draft.workerId == null,
                        onTap: () => selectStylist(null),
                      ),
                      for (final w in workers)
                        _PadStylistKey(
                          label: w.name.split(' ').first.toUpperCase(),
                          selected: draft.workerId == w.id,
                          onTap: () => selectStylist(w.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 03 · CLIENT
                  Text(
                    '03 · ${strings.selectClient.toUpperCase()}',
                    style: KineticText.mono(
                      size: 10.5,
                      weight: FontWeight.w900,
                      color: k.signal,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: effectiveClientId,
                          isExpanded: true,
                          style: KineticText.mono(
                            size: 12,
                            weight: FontWeight.w800,
                            color: k.ink,
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 11),
                          ),
                          items: data.clients
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(
                                    c.fullName.toUpperCase(),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              ref.read(bookingDraftProvider.notifier).state =
                                  draft.copyWith(clientId: v);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _quickCreateClient,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: k.bg,
                            border: Border.all(color: k.softLine, width: 1.5),
                          ),
                          child: Icon(Icons.person_add_alt_1_outlined,
                              size: 18, color: k.signal),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Sticky Bottom Readout + Mineral Petrol Confirm Trigger
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: k.panel,
              border: Border(top: BorderSide(color: k.softLine, width: 1.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        '${(chosenWorker?.name.split(' ').first ?? '—').toUpperCase()} · $sumMin MIN',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KineticText.mono(
                          size: 11.5,
                          weight: FontWeight.w800,
                          color: k.muted,
                        ),
                      ),
                    ),
                    Text(
                      Formatters.price(sumPrice,
                          symbol: settings.currencySymbol),
                      style: KineticText.mono(
                        size: 24,
                        weight: FontWeight.w900,
                        color: k.signal,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                InkWell(
                  key: const Key('quick_pad_reserve_btn'),
                  onTap: book,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    color: k.signal,
                    alignment: Alignment.center,
                    child: Text(
                      '${strings.reserveAction} ${resolvedStart.day.toString().padLeft(2, '0')} $monthShort · ${Formatters.time(resolvedStart)} →',
                      style: KineticText.mono(
                        size: 12.5,
                        weight: FontWeight.w900,
                        color: k.onSignal,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PadStylistKey extends StatelessWidget {
  const _PadStylistKey({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? k.signal.withValues(alpha: isDark ? 0.24 : 0.14)
              : k.bg,
          border: Border.all(
            color: selected ? k.signal : k.softLine,
            width: selected ? 1.8 : 1.2,
          ),
        ),
        child: Text(
          label,
          style: KineticText.mono(
            size: 11,
            weight: FontWeight.w900,
            color: selected ? k.signal : k.ink,
          ),
        ),
      ),
    );
  }
}
