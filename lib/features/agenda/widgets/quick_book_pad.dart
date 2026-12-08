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
    maxDialogWidth: 540,
    builder: (ctx) => QuickBookPad(
      isModal: true,
      initialSlotTime: initialSlotTime,
      initialWorkerId: initialWorkerId,
    ),
  );
}

/// Date-centered tactile Reservation Zone.
/// Date strip, 30-min Hour grid (with live busy indicators), and Treatment
/// keys sit at the exact same 1-tap level of ease.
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
  String? _workerId;
  String? _clientId;
  late DateTime _selectedDay;
  late TimeOfDay _selectedTime;
  final Set<String> _selectedServiceIds = {};
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSlotTime ?? _defaultNextSlot(DateTime.now());
    _selectedDay = DateTime(initial.year, initial.month, initial.day);
    _selectedTime = TimeOfDay(hour: initial.hour, minute: initial.minute);
    _workerId = widget.initialWorkerId;
  }

  DateTime get _slotDateTime => DateTime(
        _selectedDay.year,
        _selectedDay.month,
        _selectedDay.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

  DateTime _defaultNextSlot(DateTime day) {
    final now = DateTime.now();
    if (Formatters.isSameDay(day, now)) {
      final roundedMin = now.minute < 30 ? 30 : 0;
      final hr = (now.minute < 30 ? now.hour : now.hour + 1).clamp(9, 20);
      return DateTime(day.year, day.month, day.day, hr, roundedMin);
    }
    return DateTime(day.year, day.month, day.day, 10, 0);
  }

  void _syncDefaults(SalonDataState data) {
    final activeWorkers = data.workers.where((w) => w.active).toList();
    final workers = activeWorkers.isNotEmpty ? activeWorkers : data.workers;
    if (_workerId == null || !workers.any((w) => w.id == _workerId)) {
      _workerId = workers.isNotEmpty ? workers.first.id : null;
    }
    if (_clientId == null || !data.clients.any((c) => c.id == _clientId)) {
      _clientId = data.clients.isNotEmpty ? data.clients.first.id : null;
    }
    if (!_initialized && data.services.isNotEmpty) {
      _selectedServiceIds.add(data.services.first.id);
      _initialized = true;
    }
  }

  Future<void> _pickAnyDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDay,
      firstDate: DateTime(2022),
      lastDate: DateTime(2032),
    );
    if (picked != null) {
      setState(() {
        _selectedDay = DateTime(picked.year, picked.month, picked.day);
      });
      if (!widget.isModal) {
        ref.read(selectedDateProvider.notifier).state = _selectedDay;
      }
    }
  }

  Future<void> _pickCustomTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _quickCreateClient() async {
    final created = await showClientEditorModal(context);
    if (created != null && mounted) {
      setState(() => _clientId = created.id);
    }
  }

  String _shortCode(SalonService s) {
    final firstWord = s.name.trim().split(RegExp(r'\s+')).first.toUpperCase();
    return firstWord.length > 6 ? firstWord.substring(0, 6) : firstWord;
  }

  bool _isSlotBusy(
    SalonDataState data,
    DateTime slotStart,
    int durationMinutes,
  ) {
    if (_workerId == null) return false;
    final slotEnd = slotStart.add(Duration(minutes: durationMinutes));
    for (final a in data.appointmentsForDay(_selectedDay)) {
      if (!a.status.isActive || a.workerId != _workerId) continue;
      if (slotStart.isBefore(a.endTime) && slotEnd.isAfter(a.startTime)) {
        return true;
      }
    }
    return false;
  }

  Future<void> _book() async {
    final data = ref.read(salonProvider);
    final strings = AppStrings(ref.read(settingsProvider).languageCode);
    if (_workerId == null || _clientId == null) return;

    final picked = data.services
        .where((s) => _selectedServiceIds.contains(s.id))
        .toList();
    final totalMin = picked.isEmpty
        ? 30
        : picked.fold<int>(0, (sum, s) => sum + s.durationMinutes).clamp(15, 360);
    final totalPrice = picked.fold<double>(0, (sum, s) => sum + s.price);
    final title = picked.isNotEmpty
        ? picked.map((s) => s.name).join(' + ')
        : strings.navAgenda;

    final candidate = Appointment(
      id: const Uuid().v4(),
      clientId: _clientId!,
      workerId: _workerId!,
      startTime: _slotDateTime,
      durationMinutes: totalMin,
      title: title,
      serviceIds: picked.map((s) => s.id).toList(),
      totalPrice: totalPrice,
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
    if (!widget.isModal) {
      ref.read(selectedDateProvider.notifier).state = _selectedDay;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${strings.bookedFeedback.toUpperCase()} · ${Formatters.time(candidate.startTime)} · ${Formatters.price(candidate.totalPrice, symbol: ref.read(settingsProvider).currencySymbol)}',
        ),
      ),
    );

    if (widget.isModal) {
      Navigator.of(context).pop(candidate);
    } else {
      final next = _slotDateTime.add(Duration(minutes: totalMin));
      setState(() {
        _selectedTime = TimeOfDay(
          hour: next.hour.clamp(ref.read(settingsProvider).openHour,
              ref.read(settingsProvider).closeHour - 1),
          minute: next.minute < 30 ? 0 : 30,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(salonProvider);
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);
    final k = context.k;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Sync when user taps a free-gap card on Tablet
    ref.listen<QuickPadDraft?>(quickPadDraftProvider, (prev, next) {
      if (next != null && !widget.isModal) {
        setState(() {
          _selectedDay = DateTime(
            next.slotTime.year,
            next.slotTime.month,
            next.slotTime.day,
          );
          _selectedTime = TimeOfDay(
            hour: next.slotTime.hour,
            minute: next.slotTime.minute,
          );
          if (next.workerId != null) _workerId = next.workerId;
        });
      }
    });

    // Sync when user changes calendar date on Tablet
    ref.listen<DateTime>(selectedDateProvider, (prev, next) {
      if (!widget.isModal && !Formatters.isSameDay(_selectedDay, next)) {
        setState(() {
          _selectedDay = DateTime(next.year, next.month, next.day);
        });
      }
    });

    _syncDefaults(data);

    final activeWorkers = data.workers.where((w) => w.active).toList();
    final workers = activeWorkers.isNotEmpty ? activeWorkers : data.workers;
    final activeServices = data.services.where((s) => s.active).toList();
    final pickedServices = activeServices
        .where((s) => _selectedServiceIds.contains(s.id))
        .toList();
    final sumPrice =
        pickedServices.fold<double>(0, (sum, s) => sum + s.price);
    final sumMin = pickedServices.isEmpty
        ? 30
        : pickedServices.fold<int>(0, (sum, s) => sum + s.durationMinutes);
    final chosenWorker = _workerId != null ? data.workerById(_workerId!) : null;

    // Build 7-day rolling date strip starting from today (or centered on selectedDay if far away)
    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);
    final dayDiff = _selectedDay.difference(todayNorm).inDays;
    final stripOrigin = (dayDiff < 0 || dayDiff > 6)
        ? _selectedDay.subtract(const Duration(days: 1))
        : todayNorm;
    final dateStrip =
        List.generate(7, (i) => stripOrigin.add(Duration(days: i)));

    // Build 30-min hour slots across salon opening hours
    final openH = settings.openHour.clamp(6, 20);
    final closeH = settings.closeHour.clamp(openH + 1, 23);
    final hourSlots = <TimeOfDay>[];
    for (int h = openH; h < closeH; h++) {
      hourSlots.add(TimeOfDay(hour: h, minute: 0));
      hourSlots.add(TimeOfDay(hour: h, minute: 30));
    }

    final monthShort =
        strings.monthFull(_selectedDay.month).substring(0, 3).toUpperCase();

    return Container(
      color: k.panel,
      child: Column(
        mainAxisSize: widget.isModal ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header — Mineral Petrol tinted strip (zero heavy black)
          Container(
            padding: const EdgeInsets.fromLTRB(14, 11, 10, 11),
            decoration: BoxDecoration(
              color: k.signal.withValues(alpha: isDark ? 0.16 : 0.08),
              border: Border(
                bottom: BorderSide(color: k.signal.withValues(alpha: 0.4), width: 1.5),
              ),
            ),
            child: Row(
              children: [
                Container(width: 4, height: 22, color: k.signal),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    strings.quickPadTitle,
                    style: KineticText.mono(
                      size: 11.5,
                      weight: FontWeight.w900,
                      color: k.ink,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  color: k.signal,
                  child: Text(
                    '${_selectedDay.day.toString().padLeft(2, '0')} $monthShort · ${Formatters.time(_slotDateTime)}',
                    style: KineticText.mono(
                      size: 11,
                      weight: FontWeight.w900,
                      color: k.onSignal,
                    ),
                  ),
                ),
                if (widget.isModal) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, size: 19, color: k.ink),
                  ),
                ],
              ],
            ),
          ),

          // Scrollable Date-First Controls
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. DATE & HOUR SECTION (First-class, front and center!)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '01 · ${strings.dateAndTime}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KineticText.mono(
                            size: 10.5,
                            weight: FontWeight.w900,
                            color: k.signal,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: _pickAnyDate,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.calendar_month_outlined,
                                      size: 13, color: k.muted),
                                  const SizedBox(width: 4),
                                  Text(
                                    monthShort,
                                    style: KineticText.mono(
                                      size: 10.5,
                                      weight: FontWeight.w800,
                                      color: k.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: _pickCustomTime,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              child: Icon(Icons.schedule,
                                  size: 14, color: k.muted),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // 1-Tap Tactile Date Strip
                  SizedBox(
                    height: 54,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: dateStrip.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 5),
                      itemBuilder: (context, i) {
                        final day = dateStrip[i];
                        final selected = Formatters.isSameDay(day, _selectedDay);
                        final isToday = Formatters.isSameDay(day, todayNorm);
                        final isTomorrow = Formatters.isSameDay(
                            day, todayNorm.add(const Duration(days: 1)));
                        final topLabel = isToday
                            ? strings.todayShort
                            : (isTomorrow
                                ? strings.tomorrowShort
                                : strings.weekdayShort(day.weekday).toUpperCase());

                        return InkWell(
                          key: Key('quickpad_day_${day.day}'),
                          onTap: () {
                            setState(() => _selectedDay = day);
                            if (!widget.isModal) {
                              ref.read(selectedDateProvider.notifier).state =
                                  day;
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 110),
                            width: 48,
                            decoration: BoxDecoration(
                              color: selected
                                  ? k.signal
                                  : (isToday
                                      ? k.signal.withValues(
                                          alpha: isDark ? 0.14 : 0.08)
                                      : k.bg),
                              border: Border.all(
                                color: selected
                                    ? k.signal
                                    : (isToday
                                        ? k.signal.withValues(alpha: 0.6)
                                        : k.softLine),
                                width: selected ? 2 : 1.3,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  topLabel,
                                  style: KineticText.mono(
                                    size: 9.5,
                                    weight: FontWeight.w800,
                                    color: selected
                                        ? k.onSignal.withValues(alpha: 0.85)
                                        : (isToday ? k.signal : k.muted),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  day.day.toString().padLeft(2, '0'),
                                  style: KineticText.mono(
                                    size: 14.5,
                                    weight: FontWeight.w900,
                                    color: selected ? k.onSignal : k.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),

                  // 1-Tap Tactile Hour Slot Grid (same ease as treatments!)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 5.0;
                      final cols = constraints.maxWidth >= 320 ? 4 : 3;
                      final tileW =
                          (constraints.maxWidth - gap * (cols - 1)) / cols;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: hourSlots.map((slot) {
                          final slotDt = DateTime(
                            _selectedDay.year,
                            _selectedDay.month,
                            _selectedDay.day,
                            slot.hour,
                            slot.minute,
                          );
                          final isSelected = _selectedTime.hour == slot.hour &&
                              _selectedTime.minute == slot.minute;
                          final isBusy = _isSlotBusy(data, slotDt, 30);

                          return SizedBox(
                            width: tileW,
                            child: InkWell(
                              onTap: () =>
                                  setState(() => _selectedTime = slot),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 100),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? k.signal
                                      : (isBusy
                                          ? k.softLine.withValues(alpha: 0.45)
                                          : k.bg),
                                  border: Border.all(
                                    color: isSelected
                                        ? k.signal
                                        : (isBusy
                                            ? k.softLine
                                            : k.softLine),
                                    width: isSelected ? 2 : 1.2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${slot.hour.toString().padLeft(2, '0')}:${slot.minute.toString().padLeft(2, '0')}',
                                      style: KineticText.mono(
                                        size: 11.5,
                                        weight: isSelected
                                            ? FontWeight.w900
                                            : FontWeight.w800,
                                        color: isSelected
                                            ? k.onSignal
                                            : (isBusy ? k.muted : k.ink),
                                        decoration: isBusy && !isSelected
                                            ? TextDecoration.lineThrough
                                            : null,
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
                  const SizedBox(height: 14),

                  // 2. TREATMENTS SECTION (Equal tactile level!)
                  Text(
                    '02 · ${strings.treatmentsLabel}',
                    style: KineticText.mono(
                      size: 10.5,
                      weight: FontWeight.w900,
                      color: k.signal,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 6.0;
                      final tileW = (constraints.maxWidth - gap) / 2;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: activeServices.map((s) {
                          final on = _selectedServiceIds.contains(s.id);
                          return SizedBox(
                            width: tileW,
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  if (on) {
                                    if (_selectedServiceIds.length > 1) {
                                      _selectedServiceIds.remove(s.id);
                                    }
                                  } else {
                                    _selectedServiceIds.add(s.id);
                                  }
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 110),
                                padding: const EdgeInsets.all(9),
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
                                              size: 11.5,
                                              weight: FontWeight.w900,
                                              color: on ? k.onSignal : k.ink,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          Formatters.price(s.price,
                                              symbol: settings.currencySymbol),
                                          style: KineticText.mono(
                                            size: 11.5,
                                            weight: FontWeight.w900,
                                            color: on ? k.onSignal : k.signal,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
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
                  const SizedBox(height: 14),

                  // 3. STYLIST & CLIENT SECTION
                  Text(
                    '03 · ${strings.selectStylist.toUpperCase()} & ${strings.selectClient.toUpperCase()}',
                    style: KineticText.mono(
                      size: 10.5,
                      weight: FontWeight.w900,
                      color: k.signal,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Hardware Stylist Keys (Mineral Petrol active focus — no black!)
                  Row(
                    children: [
                      for (int i = 0; i < workers.length; i++) ...[
                        Expanded(
                          child: InkWell(
                            onTap: () =>
                                setState(() => _workerId = workers[i].id),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _workerId == workers[i].id
                                    ? k.signal.withValues(
                                        alpha: isDark ? 0.24 : 0.14)
                                    : k.bg,
                                border: Border.all(
                                  color: _workerId == workers[i].id
                                      ? k.signal
                                      : k.softLine,
                                  width:
                                      _workerId == workers[i].id ? 1.8 : 1.2,
                                ),
                              ),
                              child: Text(
                                workers[i]
                                    .name
                                    .split(' ')
                                    .first
                                    .substring(
                                        0,
                                        workers[i].name.split(' ').first.length >=
                                                3
                                            ? 3
                                            : workers[i]
                                                .name
                                                .split(' ')
                                                .first
                                                .length)
                                    .toUpperCase(),
                                style: KineticText.mono(
                                  size: 11.5,
                                  weight: FontWeight.w900,
                                  color: _workerId == workers[i].id
                                      ? k.signal
                                      : k.ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (i < workers.length - 1) const SizedBox(width: 5),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Client Row + Quick Add
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: data.clients.any((c) => c.id == _clientId)
                              ? _clientId
                              : null,
                          isExpanded: true,
                          style: KineticText.mono(
                            size: 12,
                            weight: FontWeight.w800,
                            color: k.ink,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                            labelText: strings.selectClient.toUpperCase(),
                            labelStyle: KineticText.mono(
                                size: 10,
                                weight: FontWeight.w800,
                                color: k.muted),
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
                          onChanged: (v) => setState(() => _clientId = v),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _quickCreateClient,
                        child: Container(
                          width: 40,
                          height: 40,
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

          // Sticky Bottom Readout + Mineral Petrol Primary CTA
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
                  onTap: _book,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    color: k.signal,
                    alignment: Alignment.center,
                    child: Text(
                      '${strings.reserveAction} ${_selectedDay.day.toString().padLeft(2, '0')} $monthShort · ${Formatters.time(_slotDateTime)} →',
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
