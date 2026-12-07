import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/worker.dart';
import '../../../providers/salon_providers.dart';

Future<Worker?> showWorkerEditorModal(
  BuildContext context, {
  Worker? existing,
}) {
  return showAdaptiveModal<Worker>(
    context: context,
    maxDialogWidth: 520,
    builder: (ctx) => WorkerEditorSheet(existing: existing),
  );
}

class WorkerEditorSheet extends ConsumerStatefulWidget {
  const WorkerEditorSheet({super.key, this.existing});

  final Worker? existing;

  @override
  ConsumerState<WorkerEditorSheet> createState() => _WorkerEditorSheetState();
}

class _WorkerEditorSheetState extends ConsumerState<WorkerEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _roleCtrl;
  late int _colorValue;
  late bool _active;

  @override
  void initState() {
    super.initState();
    final w = widget.existing;
    _nameCtrl = TextEditingController(text: w?.name ?? '');
    _phoneCtrl = TextEditingController(text: w?.phone ?? '');
    _roleCtrl = TextEditingController(text: w?.role ?? '');
    _colorValue = w?.colorValue ?? AppTheme.stylistPalette.first.toARGB32();
    _active = w?.active ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _roleCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final worker = Worker(
      id: widget.existing?.id ?? const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      role: _roleCtrl.text.trim(),
      colorValue: _colorValue,
      active: _active,
    );
    await ref.read(salonProvider.notifier).saveWorker(worker);
    if (mounted) Navigator.of(context).pop(worker);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(ref.watch(settingsProvider).languageCode);
    final isEdit = widget.existing != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  isEdit ? strings.editWorker : strings.newWorker,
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
                  TextFormField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: strings.workerName,
                      prefixIcon: const Icon(Icons.badge_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? strings.requiredField
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _roleCtrl,
                    decoration: InputDecoration(
                      labelText: strings.specialty,
                      hintText: strings.specialtyHint,
                      prefixIcon: const Icon(Icons.content_cut_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: strings.phone,
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? strings.requiredField
                        : null,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    strings.calendarColor,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: AppTheme.stylistPalette.map((color) {
                      final selected = color.toARGB32() == _colorValue;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _colorValue = color.toARGB32()),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? Theme.of(context).colorScheme.onSurface
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                          child: selected
                              ? const Icon(Icons.check,
                                  color: Colors.white, size: 19)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(strings.activeStatus),
                    value: _active,
                    onChanged: (v) => setState(() => _active = v),
                  ),
                  const SizedBox(height: 16),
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
