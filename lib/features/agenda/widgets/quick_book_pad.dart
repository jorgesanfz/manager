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
    maxDialogWidth: 500,
    builder: (ctx) => QuickBookPad(
      isModal: true,
      initialSlotTime: initialSlotTime,
      initialWorkerId: initialWorkerId,
    ),
  );
}

/// Hardware-inspired 3-Tap Quick-Book Pad.
/// Embedded permanently on the right 38% of Tablet Agenda, and opened from the
/// thumb-zone "+ CITA RÁPIDA" key on Phones.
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
  late DateTime _slotTime;
  final Set<String> _selectedServiceIds = {};
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _slotTime = widget.initialSlotTime ?? _defaultNextSlot(DateTime.now());
    _workerId = widget.initialWorkerId;
  }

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

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _slotTime.hour, minute: _slotTime.minute),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _slotTime = DateTime(
          _slotTime.year,
          _slotTime.month,
          _slotTime.day,
          picked.hour,
          picked.minute,
        );
      });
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
      startTime: _slotTime,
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
      // Advance slot cursor by booked duration for fast consecutive bookings
      setState(() {
        _slotTime = _slotTime.add(Duration(minutes: totalMin));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(salonProvider);
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);
    final selectedDate = ref.watch(selectedDateProvider);
    final k = context.k;

    // React when user taps a free-gap card on Tablet
    ref.listen<QuickPadDraft?>(quickPadDraftProvider, (prev, next) {
      if (next != null && !widget.isModal) {
        setState(() {
          _slotTime = next.slotTime;
          if (next.workerId != null) _workerId = next.workerId;
        });
      }
    });

    // Keep date aligned with selectedDate when embedded on Tablet
    if (!widget.isModal && !Formatters.isSameDay(_slotTime, selectedDate)) {
      _slotTime = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        _slotTime.hour,
        _slotTime.minute,
      );
    }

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

    return Container(
      color: k.panel,
      child: Column(
        mainAxisSize: widget.isModal ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Quick-Pad Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            decoration: BoxDecoration(
              color: k.panel,
              border: Border(bottom: BorderSide(color: k.line, width: 1.5)),
            ),
            child: Row(
              children: [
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
                InkWell(
                  onTap: _pickTime,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: k.bg,
                      border: Border.all(color: k.line, width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.schedule, size: 13, color: k.signal),
                        const SizedBox(width: 5),
                        Text(
                          Formatters.time(_slotTime),
                          style: KineticText.mono(
                            size: 12,
                            weight: FontWeight.w900,
                            color: k.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.isModal) ...[
                  const SizedBox(width: 6),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, size: 19, color: k.ink),
                  ),
                ],
              ],
            ),
          ),

          // Scrollable Controls: Client + Stylist Keys + Service Calculator Pad
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                            border: Border.all(color: k.line, width: 1.5),
                          ),
                          child: Icon(Icons.person_add_alt_1_outlined,
                              size: 18, color: k.ink),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Hardware Stylist Keys (3-letter caps)
                  Row(
                    children: [
                      for (int i = 0; i < workers.length; i++) ...[
                        Expanded(
                          child: InkWell(
                            onTap: () =>
                                setState(() => _workerId = workers[i].id),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _workerId == workers[i].id
                                    ? k.ink
                                    : k.bg,
                                border: Border.all(
                                  color: _workerId == workers[i].id
                                      ? k.ink
                                      : k.softLine,
                                  width: 1.5,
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
                                      ? k.bg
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
                  const SizedBox(height: 12),

                  // Tactile 2-Column Service Calculator Keys
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 7.0;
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
                ],
              ),
            ),
          ),

          // Sticky Bottom Readout + Solid Ink Hardware Trigger
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: k.panel,
              border: Border(top: BorderSide(color: k.line, width: 2)),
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
                        color: k.ink,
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
                    color: k.ink,
                    alignment: Alignment.center,
                    child: Text(
                      '${strings.reserveAction} ${Formatters.time(_slotTime)} →',
                      style: KineticText.mono(
                        size: 13,
                        weight: FontWeight.w900,
                        color: k.bg,
                        letterSpacing: 0.8,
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
