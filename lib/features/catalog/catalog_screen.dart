import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/responsive/breakpoints.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/salon_ui_widgets.dart';
import '../../data/models/product.dart';
import '../../data/models/salon_service.dart';
import '../../providers/salon_providers.dart';
import 'widgets/catalog_editor_modals.dart';

enum _CatalogTab { services, products }

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  _CatalogTab _tab = _CatalogTab.services;
  ServiceCategory? _serviceFilter;
  ProductCategory? _productFilter;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(salonProvider);
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);
    final isTablet = context.isTablet;
    final scheme = Theme.of(context).colorScheme;

    final filteredServices = data.services.where((s) {
      if (_serviceFilter != null && s.category != _serviceFilter) return false;
      return true;
    }).toList();

    final filteredProducts = data.products.where((p) {
      if (_productFilter != null && p.category != _productFilter) return false;
      return true;
    }).toList();

    void onAdd() {
      if (_tab == _CatalogTab.services) {
        showServiceEditorModal(context);
      } else {
        showProductEditorModal(context);
      }
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.fromLTRB(16, isTablet ? 16 : 12, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.navCatalog,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                    ),
                  ),
                  if (isTablet)
                    FilledButton.icon(
                      onPressed: onAdd,
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(_tab == _CatalogTab.services
                          ? strings.newService
                          : strings.newProduct),
                    ),
                ],
              ),
            ),

            // Segmented control Services / Products
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isTablet ? 440 : double.infinity,
                  ),
                  child: SizedBox(
                    width: isTablet ? null : double.infinity,
                    child: SegmentedButton<_CatalogTab>(
                      segments: [
                        ButtonSegment(
                          value: _CatalogTab.services,
                          icon: const Icon(Icons.spa_outlined, size: 17),
                          label: Text(
                            '${strings.services} (${data.services.length})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ButtonSegment(
                          value: _CatalogTab.products,
                          icon:
                              const Icon(Icons.inventory_2_outlined, size: 17),
                          label: Text(
                            '${strings.products} (${data.products.length})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      selected: {_tab},
                      onSelectionChanged: (set) =>
                          setState(() => _tab = set.first),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Category Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _tab == _CatalogTab.services
                    ? [
                        FilterChip(
                          selected: _serviceFilter == null,
                          showCheckmark: false,
                          label: Text(strings.all),
                          onSelected: (_) =>
                              setState(() => _serviceFilter = null),
                        ),
                        const SizedBox(width: 8),
                        for (final cat in ServiceCategory.values) ...[
                          FilterChip(
                            selected: _serviceFilter == cat,
                            showCheckmark: false,
                            label: Text(strings.serviceCategoryLabel(cat)),
                            onSelected: (_) => setState(() =>
                                _serviceFilter =
                                    _serviceFilter == cat ? null : cat),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ]
                    : [
                        FilterChip(
                          selected: _productFilter == null,
                          showCheckmark: false,
                          label: Text(strings.all),
                          onSelected: (_) =>
                              setState(() => _productFilter = null),
                        ),
                        const SizedBox(width: 8),
                        for (final cat in ProductCategory.values) ...[
                          FilterChip(
                            selected: _productFilter == cat,
                            showCheckmark: false,
                            label: Text(strings.productCategoryLabel(cat)),
                            onSelected: (_) => setState(() =>
                                _productFilter =
                                    _productFilter == cat ? null : cat),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
              ),
            ),
            const SizedBox(height: 12),

            // Responsive Grid / List
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 1020
                      ? 3
                      : (constraints.maxWidth >= 620 ? 2 : 1);

                  if (_tab == _CatalogTab.services) {
                    if (filteredServices.isEmpty) {
                      return EmptyStateCard(
                        icon: Icons.spa_outlined,
                        title: strings.noServices,
                        action: FilledButton.icon(
                          onPressed: onAdd,
                          icon: const Icon(Icons.add),
                          label: Text(strings.newService),
                        ),
                      );
                    }
                    return _ResponsiveCardGrid(
                      crossAxisCount: cols,
                      bottomPadding: isTablet ? 24 : 96,
                      itemCount: filteredServices.length,
                      itemBuilder: (context, i) => _ServiceCard(
                        service: filteredServices[i],
                        currencySymbol: settings.currencySymbol,
                        strings: strings,
                        onEdit: () => showServiceEditorModal(
                          context,
                          existing: filteredServices[i],
                        ),
                        onDelete: () => ref
                            .read(salonProvider.notifier)
                            .deleteService(filteredServices[i].id),
                      ),
                    );
                  }

                  if (filteredProducts.isEmpty) {
                    return EmptyStateCard(
                      icon: Icons.inventory_2_outlined,
                      title: strings.noProducts,
                      action: FilledButton.icon(
                        onPressed: onAdd,
                        icon: const Icon(Icons.add),
                        label: Text(strings.newProduct),
                      ),
                    );
                  }
                  return _ResponsiveCardGrid(
                    crossAxisCount: cols,
                    bottomPadding: isTablet ? 24 : 96,
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, i) {
                      final product = filteredProducts[i];
                      return _ProductCard(
                        product: product,
                        currencySymbol: settings.currencySymbol,
                        strings: strings,
                        scheme: scheme,
                        onIncrement: () => ref
                            .read(salonProvider.notifier)
                            .adjustProductStock(product, 1),
                        onDecrement: () => ref
                            .read(salonProvider.notifier)
                            .adjustProductStock(product, -1),
                        onEdit: () => showProductEditorModal(
                          context,
                          existing: product,
                        ),
                        onDelete: () => ref
                            .read(salonProvider.notifier)
                            .deleteProduct(product.id),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: isTablet
          ? null
          : FloatingActionButton.extended(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(_tab == _CatalogTab.services
                  ? strings.newService
                  : strings.newProduct),
            ),
    );
  }
}

class _ResponsiveCardGrid extends StatelessWidget {
  const _ResponsiveCardGrid({
    required this.crossAxisCount,
    required this.itemCount,
    required this.itemBuilder,
    required this.bottomPadding,
  });

  final int crossAxisCount;
  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    if (crossAxisCount == 1) {
      return ListView.separated(
        padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: itemBuilder,
      );
    }

    // Wrap-like rows so cards size cleanly to their intrinsic height with zero overflow
    final rows = (itemCount / crossAxisCount).ceil();
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
      itemCount: rows,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, rowIndex) {
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List.generate(crossAxisCount, (col) {
              final idx = rowIndex * crossAxisCount + col;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: col == 0 ? 0 : 6,
                    right: col == crossAxisCount - 1 ? 0 : 6,
                  ),
                  child: idx < itemCount
                      ? itemBuilder(context, idx)
                      : const SizedBox.shrink(),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.service,
    required this.currencySymbol,
    required this.strings,
    required this.onEdit,
    required this.onDelete,
  });

  final SalonService service;
  final String currencySymbol;
  final AppStrings strings;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      strings.serviceCategoryLabel(service.category),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.schedule,
                      size: 14, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 3),
                  Text(
                    Formatters.duration(service.durationMinutes),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    Formatters.price(service.price, symbol: currencySymbol),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                service.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15.5,
                ),
              ),
              if (service.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  service.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: strings.edit,
                    visualDensity: VisualDensity.compact,
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                  ),
                  IconButton(
                    tooltip: strings.delete,
                    visualDensity: VisualDensity.compact,
                    onPressed: onDelete,
                    icon: Icon(Icons.delete_outline,
                        size: 18, color: scheme.error),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.currencySymbol,
    required this.strings,
    required this.scheme,
    required this.onIncrement,
    required this.onDecrement,
    required this.onEdit,
    required this.onDelete,
  });

  final Product product;
  final String currencySymbol;
  final AppStrings strings;
  final ColorScheme scheme;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final low = product.isLowStock;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(
          color: low
              ? scheme.error.withValues(alpha: 0.65)
              : scheme.outlineVariant,
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer
                                .withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            strings.productCategoryLabel(product.category),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                        if (low)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: scheme.errorContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              strings.lowStock,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: scheme.onErrorContainer,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    Formatters.price(product.price, symbol: currencySymbol),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                product.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15.5,
                ),
              ),
              if (product.brand.isNotEmpty)
                Text(
                  product.brand,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    // Stock stepper
                    Container(
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                                minWidth: 32, minHeight: 32),
                            style: IconButton.styleFrom(
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: product.stock > 0 ? onDecrement : null,
                            icon: const Icon(Icons.remove, size: 16),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              '${strings.stock}: ${product.stock}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                                color: low ? scheme.error : scheme.onSurface,
                              ),
                            ),
                          ),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                                minWidth: 32, minHeight: 32),
                            style: IconButton.styleFrom(
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: onIncrement,
                            icon: const Icon(Icons.add, size: 16),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: strings.edit,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                              minWidth: 32, minHeight: 32),
                          style: IconButton.styleFrom(
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_outlined, size: 18),
                        ),
                        const SizedBox(width: 2),
                        IconButton(
                          tooltip: strings.delete,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                              minWidth: 32, minHeight: 32),
                          style: IconButton.styleFrom(
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: onDelete,
                          icon: Icon(Icons.delete_outline,
                              size: 18, color: scheme.error),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
