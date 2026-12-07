import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/responsive/breakpoints.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/salon_ui_widgets.dart';
import '../../data/models/worker.dart';
import '../../providers/salon_providers.dart';
import '../agenda/widgets/appointment_detail_panel.dart';
import '../agenda/widgets/appointment_editor_sheet.dart';
import 'widgets/worker_editor_modal.dart';

class WorkersScreen extends ConsumerStatefulWidget {
  const WorkersScreen({super.key});

  @override
  ConsumerState<WorkersScreen> createState() => _WorkersScreenState();
}

class _WorkersScreenState extends ConsumerState<WorkersScreen> {
  String? _selectedWorkerId;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(salonProvider);
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);
    final isTablet = context.isTablet;
    final scheme = Theme.of(context).colorScheme;
    final today = DateTime.now();

    final selectedWorker = data.workers.any((w) => w.id == _selectedWorkerId)
        ? data.workers.firstWhere((w) => w.id == _selectedWorkerId)
        : (isTablet && data.workers.isNotEmpty ? data.workers.first : null);

    Future<void> addWorker() async {
      final created = await showWorkerEditorModal(context);
      if (created != null && mounted) {
        setState(() => _selectedWorkerId = created.id);
      }
    }

    Widget buildDirectory() {
      return Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, isTablet ? 16 : 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${strings.navWorkers} (${data.workers.length})',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                  ),
                ),
                if (isTablet)
                  FilledButton.icon(
                    onPressed: addWorker,
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(strings.newWorker),
                  ),
              ],
            ),
          ),
          Expanded(
            child: data.workers.isEmpty
                ? EmptyStateCard(
                    icon: Icons.content_cut_outlined,
                    title: strings.noWorkers,
                    action: FilledButton.icon(
                      onPressed: addWorker,
                      icon: const Icon(Icons.add),
                      label: Text(strings.newWorker),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                        16, 0, 16, isTablet ? 20 : 96),
                    itemCount: data.workers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final w = data.workers[index];
                      final todayCount = data
                          .appointmentsForDay(today)
                          .where((a) => a.workerId == w.id && a.status.isActive)
                          .length;
                      final isSelected =
                          isTablet && selectedWorker?.id == w.id;

                      return Card(
                        color: isSelected
                            ? w.color.withValues(alpha: 0.12)
                            : scheme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: isSelected ? w.color : scheme.outlineVariant,
                            width: isSelected ? 1.6 : 1,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            if (isTablet) {
                              setState(() => _selectedWorkerId = w.id);
                            } else {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      _WorkerDetailPage(workerId: w.id),
                                ),
                              );
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                StylistAvatar(
                                  initials: w.initials,
                                  color: w.color,
                                  radius: 24,
                                  showBorder: isSelected,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              w.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 15.5,
                                              ),
                                            ),
                                          ),
                                          if (!w.active) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 7,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color:
                                                    scheme.surfaceContainerHigh,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                strings.inactive,
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      if (w.role.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          w.role,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 4),
                                      Text(
                                        w.phone,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: w.color.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '$todayCount ${strings.today.toLowerCase()}',
                                        style: TextStyle(
                                          color: w.color,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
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
                    child: buildDirectory(),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: selectedWorker == null
                        ? EmptyStateCard(
                            icon: Icons.content_cut_outlined,
                            title: strings.navWorkers,
                          )
                        : _WorkerDetailContent(
                            worker: selectedWorker,
                            onDeleted: () =>
                                setState(() => _selectedWorkerId = null),
                          ),
                  ),
                ],
              )
            : buildDirectory(),
      ),
      floatingActionButton: isTablet
          ? null
          : FloatingActionButton.extended(
              onPressed: addWorker,
              icon: const Icon(Icons.add),
              label: Text(strings.newWorker),
            ),
    );
  }
}

class _WorkerDetailPage extends ConsumerWidget {
  const _WorkerDetailPage({required this.workerId});

  final String workerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worker = ref.watch(salonProvider).workerById(workerId);
    if (worker == null) return const Scaffold(body: SizedBox.shrink());
    return Scaffold(
      appBar: AppBar(title: Text(worker.name)),
      body: _WorkerDetailContent(
        worker: worker,
        onDeleted: () => Navigator.of(context).pop(),
      ),
    );
  }
}

class _WorkerDetailContent extends ConsumerWidget {
  const _WorkerDetailContent({
    required this.worker,
    this.onDeleted,
  });

  final Worker worker;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(salonProvider);
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);
    final scheme = Theme.of(context).colorScheme;
    final today = DateTime.now();

    final workerAppts = data.appointmentsForWorker(worker.id);
    final todayAppts = workerAppts
        .where(
            (a) => Formatters.isSameDay(a.startTime, today) && a.status.isActive)
        .toList();
    final totalRevenue = workerAppts
        .where((a) => a.status.isActive)
        .fold<double>(0, (sum, a) => sum + a.totalPrice);

    Future<void> confirmDelete() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(strings.delete),
          content: Text(strings.deleteWorkerConfirm),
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
        await ref.read(salonProvider.notifier).deleteWorker(worker.id);
        onDeleted?.call();
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StylistAvatar(
                        initials: worker.initials,
                        color: worker.color,
                        radius: 28,
                        showBorder: true,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              worker.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            if (worker.role.isNotEmpty)
                              Text(
                                worker.role,
                                style: TextStyle(color: scheme.onSurfaceVariant),
                              ),
                            Text(
                              worker.phone,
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
                        style: FilledButton.styleFrom(
                          backgroundColor: worker.color,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => showAppointmentEditorModal(
                          context,
                          initialWorkerId: worker.id,
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(
                            '${strings.bookWithStylist} ${worker.name.split(' ').first}'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            showWorkerEditorModal(context, existing: worker),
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
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: strings.bookingsCount,
                  value: '${todayAppts.length}',
                  icon: Icons.today_outlined,
                  accent: worker.color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricTile(
                  label: strings.estimatedRevenue,
                  value: Formatters.price(
                    totalRevenue,
                    symbol: settings.currencySymbol,
                  ),
                  icon: Icons.payments_outlined,
                  accent: scheme.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            strings.stylistSchedule,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          if (workerAppts.isEmpty)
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
            ...workerAppts.map((a) {
              final client = data.clientById(a.clientId);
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
                          Container(
                            width: 54,
                            padding: const EdgeInsets.symmetric(
                                vertical: 6, horizontal: 4),
                            decoration: BoxDecoration(
                              color: worker.color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  Formatters.time(a.startTime),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                    color: worker.color,
                                  ),
                                ),
                                Text(
                                  Formatters.duration(a.durationMinutes),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  client?.fullName ?? a.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${strings.formatLongDate(a.startTime)} · ${a.title}',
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
                                  color: worker.color,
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
