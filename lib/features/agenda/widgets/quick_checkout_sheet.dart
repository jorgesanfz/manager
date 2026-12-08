import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/salon_ui_widgets.dart';
import '../../../data/models/appointment.dart';
import '../../../providers/salon_providers.dart';

Future<void> showQuickCheckoutModal(BuildContext context, DateTime date) {
  return showAdaptiveModal<void>(
    context: context,
    maxDialogWidth: 540,
    builder: (ctx) => _QuickCheckoutSheet(date: date),
  );
}

class _QuickCheckoutSheet extends ConsumerWidget {
  const _QuickCheckoutSheet({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(salonProvider);
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);
    final k = context.k;

    final dayAppts = data
        .appointmentsForDay(date)
        .where((a) => a.status.isActive)
        .toList();
    final completed =
        dayAppts.where((a) => a.status == AppointmentStatus.completed).toList();
    final pending =
        dayAppts.where((a) => a.status != AppointmentStatus.completed).toList();

    final collectedTotal =
        completed.fold<double>(0, (sum, a) => sum + a.totalPrice);
    final pendingTotal =
        pending.fold<double>(0, (sum, a) => sum + a.totalPrice);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Bar — Mineral Petrol tinted (no black slab)
        Container(
          padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
          decoration: BoxDecoration(
            color: k.signal.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.18
                  : 0.09,
            ),
            border: Border(
              bottom: BorderSide(
                color: k.signal.withValues(alpha: 0.45),
                width: 1.5,
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                color: k.signal,
                child: Text(
                  strings.cashRegister,
                  style: KineticText.mono(
                    size: 11,
                    weight: FontWeight.w900,
                    color: k.onSignal,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  strings.todayCheckoutTitle.toUpperCase(),
                  style: KineticText.mono(
                    size: 14,
                    weight: FontWeight.w900,
                    color: k.ink,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(Icons.close, color: k.ink, size: 20),
              ),
            ],
          ),
        ),

        // KPI Summary Row
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: k.bg,
            border: Border(bottom: BorderSide(color: k.softLine, width: 1.5)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: k.panel,
                    border: Border.all(color: k.line, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.collectedToday.toUpperCase(),
                        style: KineticText.mono(
                            size: 10, weight: FontWeight.w700, color: k.muted),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.price(collectedTotal,
                            symbol: settings.currencySymbol),
                        style: KineticText.mono(
                            size: 20, weight: FontWeight.w900, color: k.signal),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: k.panel,
                    border: Border.all(color: k.softLine, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.pendingCheckout.toUpperCase(),
                        style: KineticText.mono(
                            size: 10, weight: FontWeight.w700, color: k.muted),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.price(pendingTotal,
                            symbol: settings.currencySymbol),
                        style: KineticText.mono(
                            size: 20, weight: FontWeight.w900, color: k.ink),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Pending List
        Flexible(
          child: pending.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_box_outlined, size: 32, color: k.signal),
                      const SizedBox(height: 10),
                      Text(
                        strings.allSettled.toUpperCase(),
                        style: KineticText.mono(
                            size: 13, weight: FontWeight.w800, color: k.ink),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: pending.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final a = pending[index];
                    final client = data.clientById(a.clientId);
                    final worker = data.workerById(a.workerId);
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: k.panel,
                        border: Border.all(color: k.softLine, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      Formatters.time(a.startTime),
                                      style: KineticText.mono(
                                          size: 12,
                                          weight: FontWeight.w900,
                                          color: k.signal),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        (client?.fullName ?? a.title)
                                            .toUpperCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: KineticText.mono(
                                            size: 12.5,
                                            weight: FontWeight.w900,
                                            color: k.ink),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${a.title} · ${worker?.name.split(' ').first ?? ''}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      TextStyle(fontSize: 11.5, color: k.muted),
                                ),
                                const SizedBox(height: 5),
                                StatusBadge(
                                    status: a.status,
                                    strings: strings,
                                    compact: true),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                Formatters.price(a.totalPrice,
                                    symbol: settings.currencySymbol),
                                style: KineticText.mono(
                                    size: 15,
                                    weight: FontWeight.w900,
                                    color: k.ink),
                              ),
                              const SizedBox(height: 6),
                              InkWell(
                                onTap: () => ref
                                    .read(salonProvider.notifier)
                                    .updateAppointmentStatus(
                                        a, AppointmentStatus.completed),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  color: k.signal,
                                  child: Text(
                                    '${strings.markPaid} ✓',
                                    style: KineticText.mono(
                                      size: 11,
                                      weight: FontWeight.w900,
                                      color: k.onSignal,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
