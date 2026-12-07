import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/appointment.dart';
import '../../../providers/salon_providers.dart';
import '../../clients/widgets/client_editor_modal.dart';

Future<Appointment?> showAppointmentEditorModal(
  BuildContext context, {
  Appointment? existing,
  DateTime? initialStartTime,
  String? initialWorkerId,
  String? initialClientId,
}) {
  return showAdaptiveModal<Appointment>(
    context: context,
    maxDialogWidth: 620,
    builder: (ctx) => AppointmentEditorSheet(
      existing: existing,
      initialStartTime: initialStartTime,
      initialWorkerId: initialWorkerId,
      initialClientId: initialClientId,
    ),
  );
}

class AppointmentEditorSheet extends ConsumerStatefulWidget {
  const AppointmentEditorSheet({
    super.key,
    this.existing,
    this.initialStartTime,
    this.initialWorkerId,
    this.initialClientId,
  });

  final Appointment? existing;
  final DateTime? initialStartTime;
  final String? initialWorkerId;
  final String? initialClientId;

  @override
  ConsumerState<AppointmentEditorSheet> createState() =>
      _AppointmentEditorSheetState();
}

class _AppointmentEditorSheetState
    extends ConsumerState<AppointmentEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _priceCtrl;

  String? _clientId;
  String? _workerId;
  late DateTime _date;
  late TimeOfDay _time;
  late int _durationMinutes;
  late Set<String> _selectedServiceIds;
  late AppointmentStatus _status;
  bool _manualPriceOverride = false;

  static const _durationPresets = [15, 30, 45, 60, 75, 90, 120, 150, 180];

  @override
  void initState() {
    super.initState();
    final a = widget.existing;
    final data = ref.read(salonProvider);

    final defaultStart = a?.startTime ??
        widget.initialStartTime ??
        _nextHalfHour(ref.read(selectedDateProvider));

    _clientId = a?.clientId ??
        widget.initialClientId ??
        (data.clients.isNotEmpty ? data.clients.first.id : null);
    _workerId = a?.workerId ??
        widget.initialWorkerId ??
        (data.workers.where((w) => w.active).isNotEmpty
            ? data.workers.firstWhere((w) => w.active).id
            : (data.workers.isNotEmpty ? data.workers.first.id : null));
    _date = DateTime(defaultStart.year, defaultStart.month, defaultStart.day);
    _time = TimeOfDay(hour: defaultStart.hour, minute: defaultStart.minute);
    _durationMinutes = a?.durationMinutes ?? 45;
    _selectedServiceIds = Set<String>.from(a?.serviceIds ?? const []);
    _status = a?.status ?? AppointmentStatus.scheduled;

    _titleCtrl = TextEditingController(text: a?.title ?? '');
    _notesCtrl = TextEditingController(text: a?.notes ?? '');
    _priceCtrl = TextEditingController(
      text: a != null ? a.totalPrice.toStringAsFixed(0) : '0',
    );
    _manualPriceOverride = a != null && a.serviceIds.isEmpty && a.totalPrice > 0;
  }

  DateTime _nextHalfHour(DateTime selectedDay) {
    final now = DateTime.now();
    if (Formatters.isSameDay(selectedDay, now)) {
      final roundedMinute = now.minute < 30 ? 30 : 0;
      final hour = (now.minute < 30 ? now.hour : now.hour + 1).clamp(9, 20);
      return DateTime(
          selectedDay.year, selectedDay.month, selectedDay.day, hour, roundedMinute);
    }
    return DateTime(selectedDay.year, selectedDay.month, selectedDay.day, 10, 0);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _toggleService(String serviceId) {
    final services = ref.read(salonProvider).services;
    setState(() {
      if (_selectedServiceIds.contains(serviceId)) {
        _selectedServiceIds.remove(serviceId);
      } else {
        _selectedServiceIds.add(serviceId);
      }

      if (_selectedServiceIds.isNotEmpty) {
        final picked =
            services.where((s) => _selectedServiceIds.contains(s.id)).toList();
        final totalMin =
            picked.fold<int>(0, (sum, s) => sum + s.durationMinutes);
        final totalPrice = picked.fold<double>(0, (sum, s) => sum + s.price);
        _durationMinutes = totalMin.clamp(15, 360);
        if (!_manualPriceOverride) {
          _priceCtrl.text = totalPrice % 1 == 0
              ? totalPrice.toStringAsFixed(0)
              : totalPrice.toStringAsFixed(2);
        }
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2022),
      lastDate: DateTime(2032),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _time = picked);
    }
  }

  Future<void> _quickCreateClient() async {
    final created = await showClientEditorModal(context);
    if (created != null && mounted) {
      setState(() => _clientId = created.id);
    }
  }

  Future<void> _submit({bool ignoreConflict = false}) async {
    final strings = AppStrings(ref.read(settingsProvider).languageCode);
    if (!_formKey.currentState!.validate()) return;

    if (_clientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.noClientSelected)),
      );
      return;
    }
    if (_workerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.noWorkerSelected)),
      );
      return;
    }

    final data = ref.read(salonProvider);
    final selectedServices = data.services
        .where((s) => _selectedServiceIds.contains(s.id))
        .toList();

    final autoTitle = _titleCtrl.text.trim().isNotEmpty
        ? _titleCtrl.text.trim()
        : (selectedServices.isNotEmpty
            ? selectedServices.map((s) => s.name).join(' + ')
            : strings.navAgenda);

    final startTime = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );

    final parsedPrice =
        double.tryParse(_priceCtrl.text.replaceAll(',', '.')) ?? 0.0;

    final candidate = Appointment(
      id: widget.existing?.id ?? const Uuid().v4(),
      clientId: _clientId!,
      workerId: _workerId!,
      startTime: startTime,
      durationMinutes: _durationMinutes,
      title: autoTitle,
      notes: _notesCtrl.text.trim(),
      serviceIds: _selectedServiceIds.toList(),
      totalPrice: parsedPrice,
      status: _status,
    );

    if (!ignoreConflict) {
      final conflict = data.findConflict(candidate);
      if (conflict != null && mounted) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(strings.status),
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
    }

    await ref.read(salonProvider.notifier).saveAppointment(candidate);
    if (mounted) Navigator.of(context).pop(candidate);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(salonProvider);
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);
    final scheme = Theme.of(context).colorScheme;
    final activeWorkers = data.workers.where((w) => w.active).toList();
    final workersList = activeWorkers.isNotEmpty ? activeWorkers : data.workers;
    final activeServices = data.services.where((s) => s.active).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.existing != null
                      ? strings.editAppointment
                      : strings.newAppointment,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Client picker + Quick create
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: data.clients.any((c) => c.id == _clientId)
                              ? _clientId
                              : null,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: strings.selectClient,
                            prefixIcon: const Icon(Icons.person_outline),
                          ),
                          items: data.clients
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(
                                    '${c.fullName} · ${c.phone}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _clientId = v),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: IconButton.filledTonal(
                          tooltip: strings.quickNewClient,
                          onPressed: _quickCreateClient,
                          icon: const Icon(Icons.person_add_alt_1_outlined),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Stylist selector chips
                  Text(
                    strings.selectStylist,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: workersList.map((w) {
                      final selected = _workerId == w.id;
                      return ChoiceChip(
                        selected: selected,
                        showCheckmark: false,
                        avatar: CircleAvatar(
                          backgroundColor: w.color,
                          radius: 10,
                          child: Text(
                            w.initials,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 9),
                          ),
                        ),
                        label: Text(w.name.split(' ').first),
                        selectedColor: w.color.withValues(alpha: 0.2),
                        side: BorderSide(
                          color: selected ? w.color : scheme.outlineVariant,
                          width: selected ? 1.5 : 1,
                        ),
                        onSelected: (_) => setState(() => _workerId = w.id),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),

                  // Services multi-select
                  Text(
                    strings.selectServices,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: activeServices.map((s) {
                      final selected = _selectedServiceIds.contains(s.id);
                      return FilterChip(
                        selected: selected,
                        label: Text(
                          '${s.name} · ${Formatters.duration(s.durationMinutes)} · ${Formatters.price(s.price, symbol: settings.currencySymbol)}',
                        ),
                        onSelected: (_) => _toggleService(s.id),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),

                  // Date & Start time row
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(14),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: strings.date,
                              prefixIcon:
                                  const Icon(Icons.calendar_today_outlined, size: 18),
                            ),
                            child: Text(
                              '${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: _pickTime,
                          borderRadius: BorderRadius.circular(14),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: strings.startTime,
                              prefixIcon: const Icon(Icons.schedule, size: 18),
                            ),
                            child: Text(
                              '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Duration & Price row
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: _durationPresets.contains(_durationMinutes)
                              ? _durationMinutes
                              : 60,
                          decoration: InputDecoration(
                            labelText: strings.duration,
                            prefixIcon: const Icon(Icons.timelapse, size: 18),
                          ),
                          items: (_durationPresets.contains(_durationMinutes)
                                  ? _durationPresets
                                  : ([..._durationPresets, _durationMinutes]
                                    ..sort()))
                              .map(
                                (m) => DropdownMenuItem(
                                  value: m,
                                  child: Text(Formatters.duration(m)),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _durationMinutes = v);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _priceCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => _manualPriceOverride = true,
                          decoration: InputDecoration(
                            labelText: strings.price,
                            suffixText: settings.currencySymbol,
                            prefixIcon: const Icon(Icons.payments_outlined, size: 18),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return null;
                            if (double.tryParse(v.replaceAll(',', '.')) == null) {
                              return strings.invalidNumber;
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Status selector (when editing)
                  if (widget.existing != null) ...[
                    DropdownButtonFormField<AppointmentStatus>(
                      initialValue: _status,
                      decoration: InputDecoration(
                        labelText: strings.status,
                        prefixIcon: const Icon(Icons.flag_outlined, size: 18),
                      ),
                      items: AppointmentStatus.values
                          .map(
                            (st) => DropdownMenuItem(
                              value: st,
                              child: Text(strings.statusLabel(st)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _status = v);
                      },
                    ),
                    const SizedBox(height: 14),
                  ],

                  TextFormField(
                    controller: _titleCtrl,
                    decoration: InputDecoration(
                      labelText: strings.title,
                      prefixIcon: const Icon(Icons.title, size: 18),
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _notesCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: strings.notes,
                      prefixIcon: const Icon(Icons.notes_outlined, size: 18),
                    ),
                  ),
                  const SizedBox(height: 22),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(strings.cancel),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.check, size: 18),
                        label: Text(strings.save),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
