import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/responsive/breakpoints.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/salon_ui_widgets.dart';
import '../../data/models/client.dart';
import '../../providers/salon_providers.dart';
import '../agenda/widgets/appointment_detail_panel.dart';
import '../agenda/widgets/appointment_editor_sheet.dart';
import 'widgets/client_editor_modal.dart';

class ClientsScreen extends ConsumerStatefulWidget {
  const ClientsScreen({super.key});

  @override
  ConsumerState<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends ConsumerState<ClientsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _selectedClientId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(salonProvider);
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);
    final isTablet = context.isTablet;
    final scheme = Theme.of(context).colorScheme;

    final q = _query.trim().toLowerCase();
    final filtered = data.clients.where((c) {
      if (q.isEmpty) return true;
      return c.fullName.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q) ||
          c.hairNotes.toLowerCase().contains(q);
    }).toList();

    final selectedClient = filtered.any((c) => c.id == _selectedClientId)
        ? filtered.firstWhere((c) => c.id == _selectedClientId)
        : (isTablet && filtered.isNotEmpty ? filtered.first : null);

    Future<void> addClient() async {
      final created = await showClientEditorModal(context);
      if (created != null && mounted) {
        setState(() => _selectedClientId = created.id);
      }
    }

    Widget buildListPane() {
      return Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, isTablet ? 16 : 12, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${strings.navClients} (${data.clients.length})',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                  ),
                ),
                if (isTablet)
                  FilledButton.icon(
                    onPressed: addClient,
                    icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                    label: Text(strings.newClient),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: strings.search,
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateCard(
                    icon: Icons.people_outline,
                    title: strings.noClients,
                    action: FilledButton.icon(
                      onPressed: addClient,
                      icon: const Icon(Icons.add),
                      label: Text(strings.newClient),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                        16, 0, 16, isTablet ? 20 : 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final client = filtered[index];
                      final visits = data
                          .appointmentsForClient(client.id)
                          .where((a) => a.status.isActive)
                          .length;
                      final isSelected =
                          isTablet && selectedClient?.id == client.id;

                      return Card(
                        color: isSelected
                            ? scheme.primaryContainer.withValues(alpha: 0.45)
                            : scheme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isSelected
                                ? scheme.primary
                                : scheme.outlineVariant,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            if (isTablet) {
                              setState(() => _selectedClientId = client.id);
                            } else {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      _ClientDetailPage(clientId: client.id),
                                ),
                              );
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(13),
                            child: Row(
                              children: [
                                StylistAvatar(
                                  initials: client.initials,
                                  color: scheme.primary,
                                  radius: 21,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        client.fullName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        client.phone,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                      if (client.hairNotes.isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          client.hairNotes,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: scheme.secondary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 9, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '$visits',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: isTablet
            ? Row(
                children: [
                  SizedBox(
                    width: context.isWideTablet ? 390 : 320,
                    child: buildListPane(),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: selectedClient == null
                        ? EmptyStateCard(
                            icon: Icons.person_search_outlined,
                            title: strings.navClients,
                            subtitle: strings.selectClientPrompt,
                          )
                        : _ClientDetailContent(
                            client: selectedClient,
                            onDeleted: () =>
                                setState(() => _selectedClientId = null),
                          ),
                  ),
                ],
              )
            : buildListPane(),
      ),
      floatingActionButton: isTablet
          ? null
          : FloatingActionButton.extended(
              onPressed: addClient,
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: Text(strings.newClient),
            ),
    );
  }
}

class _ClientDetailPage extends ConsumerWidget {
  const _ClientDetailPage({required this.clientId});

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(salonProvider);
    final client = data.clientById(clientId);
    if (client == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return Scaffold(
      appBar: AppBar(title: Text(client.fullName)),
      body: _ClientDetailContent(
        client: client,
        onDeleted: () => Navigator.of(context).pop(),
      ),
    );
  }
}

class _ClientDetailContent extends ConsumerWidget {
  const _ClientDetailContent({
    required this.client,
    this.onDeleted,
  });

  final Client client;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(salonProvider);
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);
    final scheme = Theme.of(context).colorScheme;

    final history = data.appointmentsForClient(client.id);
    final activeVisits = history.where((a) => a.status.isActive).toList();
    final totalSpent =
        activeVisits.fold<double>(0, (sum, a) => sum + a.totalPrice);

    Future<void> confirmDelete() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(strings.delete),
          content: Text(strings.deleteClientConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(strings.delete),
            ),
          ],
        ),
      );
      if (ok == true) {
        await ref.read(salonProvider.notifier).deleteClient(client.id);
        onDeleted?.call();
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Profile Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StylistAvatar(
                        initials: client.initials,
                        color: scheme.primary,
                        radius: 28,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              client.fullName,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              client.phone,
                              style: TextStyle(color: scheme.onSurfaceVariant),
                            ),
                            if (client.email.isNotEmpty)
                              Text(
                                client.email,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: () => showAppointmentEditorModal(
                          context,
                          initialClientId: client.id,
                        ),
                        icon: const Icon(Icons.event_available_outlined, size: 18),
                        label: Text(strings.bookForClient),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            showClientEditorModal(context, existing: client),
                        icon: const Icon(Icons.edit_outlined, size: 17),
                        label: Text(strings.edit),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: scheme.error,
                          side: BorderSide(
                              color: scheme.error.withValues(alpha: 0.4)),
                        ),
                        onPressed: confirmDelete,
                        icon: const Icon(Icons.delete_outline, size: 17),
                        label: Text(strings.delete),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Stats row
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: strings.visits,
                  value: '${activeVisits.length}',
                  icon: Icons.history_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricTile(
                  label: strings.totalSpent,
                  value: Formatters.price(
                    totalSpent,
                    symbol: settings.currencySymbol,
                  ),
                  icon: Icons.payments_outlined,
                  accent: scheme.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Hair formula / notes card
          Card(
            color: scheme.secondaryContainer.withValues(alpha: 0.32),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.content_cut_outlined,
                          size: 18, color: scheme.secondary),
                      const SizedBox(width: 8),
                      Text(
                        strings.hairNotes,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    client.hairNotes.isNotEmpty
                        ? client.hairNotes
                        : '—',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Visit History
          Text(
            strings.visitHistory,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          if (history.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    strings.noAppointmentsDay,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ),
              ),
            )
          else
            ...history.map((a) {
              final worker = data.workerById(a.workerId);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => showAppointmentDetailModal(context, a.id),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          StylistAvatar(
                            initials: worker?.initials ?? '?',
                            color: worker?.color ?? scheme.primary,
                            radius: 19,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  a.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${strings.formatLongDate(a.startTime)} · ${Formatters.time(a.startTime)} · ${worker?.name ?? ''}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                Formatters.price(a.totalPrice,
                                    symbol: settings.currencySymbol),
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: scheme.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              StatusBadge(
                                status: a.status,
                                strings: strings,
                                compact: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
