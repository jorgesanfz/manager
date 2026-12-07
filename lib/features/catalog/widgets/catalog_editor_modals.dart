import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../data/models/product.dart';
import '../../../data/models/salon_service.dart';
import '../../../providers/salon_providers.dart';

Future<SalonService?> showServiceEditorModal(
  BuildContext context, {
  SalonService? existing,
}) {
  return showAdaptiveModal<SalonService>(
    context: context,
    maxDialogWidth: 520,
    builder: (ctx) => _ServiceEditorSheet(existing: existing),
  );
}

Future<Product?> showProductEditorModal(
  BuildContext context, {
  Product? existing,
}) {
  return showAdaptiveModal<Product>(
    context: context,
    maxDialogWidth: 520,
    builder: (ctx) => _ProductEditorSheet(existing: existing),
  );
}

class _ServiceEditorSheet extends ConsumerStatefulWidget {
  const _ServiceEditorSheet({this.existing});

  final SalonService? existing;

  @override
  ConsumerState<_ServiceEditorSheet> createState() =>
      _ServiceEditorSheetState();
}

class _ServiceEditorSheetState extends ConsumerState<_ServiceEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _durationCtrl;
  late final TextEditingController _priceCtrl;
  late ServiceCategory _category;
  late bool _active;

  @override
  void initState() {
    super.initState();
    final s = widget.existing;
    _nameCtrl = TextEditingController(text: s?.name ?? '');
    _descCtrl = TextEditingController(text: s?.description ?? '');
    _durationCtrl =
        TextEditingController(text: (s?.durationMinutes ?? 45).toString());
    _priceCtrl = TextEditingController(
      text: s != null
          ? (s.price % 1 == 0
              ? s.price.toStringAsFixed(0)
              : s.price.toStringAsFixed(2))
          : '',
    );
    _category = s?.category ?? ServiceCategory.cut;
    _active = s?.active ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _durationCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final service = SalonService(
      id: widget.existing?.id ?? const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      category: _category,
      description: _descCtrl.text.trim(),
      durationMinutes: int.tryParse(_durationCtrl.text.trim()) ?? 30,
      price: double.tryParse(_priceCtrl.text.replaceAll(',', '.')) ?? 0,
      active: _active,
    );
    await ref.read(salonProvider.notifier).saveService(service);
    if (mounted) Navigator.of(context).pop(service);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);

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
                      ? strings.editService
                      : strings.newService,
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
                    decoration: InputDecoration(
                      labelText: strings.serviceName,
                      prefixIcon: const Icon(Icons.spa_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? strings.requiredField
                        : null,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<ServiceCategory>(
                    initialValue: _category,
                    decoration: InputDecoration(
                      labelText: strings.category,
                      prefixIcon: const Icon(Icons.category_outlined),
                    ),
                    items: ServiceCategory.values
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(strings.serviceCategoryLabel(c)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _category = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _durationCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: strings.durationMin,
                            prefixIcon: const Icon(Icons.timelapse, size: 18),
                          ),
                          validator: (v) {
                            final n = int.tryParse(v?.trim() ?? '');
                            if (n == null || n <= 0) {
                              return strings.invalidNumber;
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _priceCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: InputDecoration(
                            labelText: strings.price,
                            suffixText: settings.currencySymbol,
                            prefixIcon:
                                const Icon(Icons.payments_outlined, size: 18),
                          ),
                          validator: (v) {
                            final n =
                                double.tryParse((v ?? '').replaceAll(',', '.'));
                            if (n == null || n < 0) {
                              return strings.invalidNumber;
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: strings.description,
                    ),
                  ),
                  const SizedBox(height: 8),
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

class _ProductEditorSheet extends ConsumerStatefulWidget {
  const _ProductEditorSheet({this.existing});

  final Product? existing;

  @override
  ConsumerState<_ProductEditorSheet> createState() =>
      _ProductEditorSheetState();
}

class _ProductEditorSheetState extends ConsumerState<_ProductEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _brandCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _thresholdCtrl;
  late final TextEditingController _descCtrl;
  late ProductCategory _category;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _brandCtrl = TextEditingController(text: p?.brand ?? '');
    _priceCtrl = TextEditingController(
      text: p != null
          ? (p.price % 1 == 0
              ? p.price.toStringAsFixed(0)
              : p.price.toStringAsFixed(2))
          : '',
    );
    _stockCtrl = TextEditingController(text: (p?.stock ?? 5).toString());
    _thresholdCtrl =
        TextEditingController(text: (p?.lowStockThreshold ?? 3).toString());
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _category = p?.category ?? ProductCategory.care;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _thresholdCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final product = Product(
      id: widget.existing?.id ?? const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      brand: _brandCtrl.text.trim(),
      category: _category,
      price: double.tryParse(_priceCtrl.text.replaceAll(',', '.')) ?? 0,
      stock: int.tryParse(_stockCtrl.text.trim()) ?? 0,
      lowStockThreshold: int.tryParse(_thresholdCtrl.text.trim()) ?? 3,
      description: _descCtrl.text.trim(),
    );
    await ref.read(salonProvider.notifier).saveProduct(product);
    if (mounted) Navigator.of(context).pop(product);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);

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
                      ? strings.editProduct
                      : strings.newProduct,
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
                    decoration: InputDecoration(
                      labelText: strings.productName,
                      prefixIcon: const Icon(Icons.inventory_2_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? strings.requiredField
                        : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _brandCtrl,
                          decoration: InputDecoration(labelText: strings.brand),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<ProductCategory>(
                          initialValue: _category,
                          decoration:
                              InputDecoration(labelText: strings.category),
                          items: ProductCategory.values
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(strings.productCategoryLabel(c)),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _category = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _priceCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: InputDecoration(
                            labelText: strings.price,
                            suffixText: settings.currencySymbol,
                          ),
                          validator: (v) {
                            final n =
                                double.tryParse((v ?? '').replaceAll(',', '.'));
                            if (n == null || n < 0) {
                              return strings.invalidNumber;
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _stockCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: strings.stock),
                          validator: (v) {
                            final n = int.tryParse(v?.trim() ?? '');
                            if (n == null || n < 0) {
                              return strings.invalidNumber;
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _thresholdCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: strings.lowStock,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(labelText: strings.description),
                  ),
                  const SizedBox(height: 20),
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
