import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/salon_ui_widgets.dart';
import '../../../data/models/appointment.dart';
import '../../../providers/salon_providers.dart';
import 'appointment_editor_sheet.dart';

Future<void> showAppointmentDetailModal(
  BuildContext context,
  String appointmentId,
) {
  return showAdaptiveModal<void>(
    context: context,
    maxDialogWidth: 520,
    builder: (ctx) => AppointmentDetailPanel(
      appointmentId: appointmentId,
      isModal: true,
    ),
  );
}

class AppointmentDetailPanel extends ConsumerWidget {
  const AppointmentDetailPanel({
    super.key,
    required this.appointmentId,
    this.isModal = false,
    this.onClose,
  });

  final String appointmentId;
  final bool isModal;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(salonProvider);
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);
    final scheme = Theme.of(context).colorScheme;

    final matches = data.appointments.where((a) => a.id == appointmentId);
    if (matches.isEmpty) {
      return EmptyStateCard(
        icon: Icons.event_note_outlined,
        title: strings.appointmentDetails,
        subtitle: strings.selectAppointmentHint,
      );
    }

    final appointment = matches.first;
    final client = data.clientById(appointment.clientId);
    final worker = data.workerById(appointment.workerId);
    final services = data.servicesForAppointment(appointment);
    final nextStatus = appointment.status.nextStatus;

    Future<void> confirmDelete() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(strings.delete),
          content: Text(strings.deleteAppointmentConfirm),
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
        await ref.read(salonProvider.notifier).deleteAppointment(appointment.id);
        if (ref.read(selectedAppointmentIdProvider) == appointment.id) {
          ref.read(selectedAppointmentIdProvider.notifier).state = null;
        }
        if (isModal && context.mounted) {
          Navigator.of(context).pop();
        } else {
          onClose?.call();
        }
      }
    }

    return Container(
      color: context.k.panel,
      child: Column(
      mainAxisSize: isModal ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Mineral Petrol tinted Header strip (no black slab)
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
          decoration: BoxDecoration(
            color: context.k.signal.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.18
                  : 0.09,
            ),
            border: Border(
              bottom: BorderSide(
                color: context.k.signal.withValues(alpha: 0.45),
                width: 1.5,
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 36,
                color: context.k.signal,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (appointment.title.isNotEmpty
                              ? appointment.title
                              : strings.appointmentDetails)
                          .toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: KineticText.mono(
                        size: 13.5,
                        weight: FontWeight.w900,
                        color: context.k.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${strings.formatLongDate(appointment.startTime).toUpperCase()} · ${Formatters.timeRange(appointment.startTime, appointment.durationMinutes)}',
                      style: KineticText.mono(
                        size: 10.5,
                        weight: FontWeight.w700,
                        color: context.k.muted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: strings.edit,
                onPressed: () => showAppointmentEditorModal(
                  context,
                  existing: appointment,
                ),
                icon: Icon(Icons.edit_outlined, size: 19, color: context.k.ink),
              ),
              if (isModal || onClose != null)
                IconButton(
                  tooltip: strings.close,
                  onPressed: () {
                    if (isModal) {
                      Navigator.of(context).pop();
                    } else {
                      onClose?.call();
                    }
                  },
                  icon: Icon(Icons.close, size: 19, color: context.k.ink),
                ),
            ],
          ),
        ),

        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Status + price bar
                Row(
                  children: [
                    StatusBadge(status: appointment.status, strings: strings),
                    const Spacer(),
                    Text(
                      Formatters.price(
                        appointment.totalPrice,
                        symbol: settings.currencySymbol,
                      ),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Primary status action button
                if (nextStatus != null) ...[
                  FilledButton.icon(
                    onPressed: () => ref
                        .read(salonProvider.notifier)
                        .updateAppointmentStatus(appointment, nextStatus),
                    icon: Icon(
                      switch (nextStatus) {
                        AppointmentStatus.confirmed => Icons.verified_outlined,
                        AppointmentStatus.inProgress => Icons.play_arrow_rounded,
                        AppointmentStatus.completed => Icons.check_circle_outline,
                        _ => Icons.arrow_forward,
                      },
                      size: 19,
                    ),
                    label: Text(strings.nextStatusAction(nextStatus)),
                  ),
                  const SizedBox(height: 16),
                ],

                // Client card
                _InfoTile(
                  icon: Icons.person_outline,
                  label: strings.selectClient,
                  title: client?.fullName ?? '—',
                  subtitle: [
                    if (client != null && client.phone.isNotEmpty) client.phone,
                    if (client != null && client.hairNotes.isNotEmpty)
                      client.hairNotes,
                  ].join('\n'),
                ),
                const SizedBox(height: 10),

                // Stylist card
                _InfoTile(
                  icon: Icons.content_cut_outlined,
                  label: strings.selectStylist,
                  title: worker?.name ?? '—',
                  subtitle: worker?.role ?? '',
                  leading: worker != null
                      ? StylistAvatar(
                          initials: worker.initials,
                          color: worker.color,
                          radius: 18,
                        )
                      : null,
                ),
                const SizedBox(height: 14),

                // Attached services
                if (services.isNotEmpty) ...[
                  Text(
                    strings.selectServices,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        for (int i = 0; i < services.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        services[i].name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600),
                                      ),
                                      Text(
                                        Formatters.duration(
                                            services[i].durationMinutes),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                                color: scheme.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  Formatters.price(
                                    services[i].price,
                                    symbol: settings.currencySymbol,
                                  ),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Notes
                if (appointment.notes.isNotEmpty) ...[
                  Text(
                    strings.notes,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Text(appointment.notes),
                  ),
                  const SizedBox(height: 16),
                ],

                // Quick status chips + delete
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (appointment.status != AppointmentStatus.cancelled)
                      OutlinedButton.icon(
                        onPressed: () => ref
                            .read(salonProvider.notifier)
                            .updateAppointmentStatus(
                                appointment, AppointmentStatus.cancelled),
                        icon: const Icon(Icons.cancel_outlined, size: 17),
                        label: Text(
                            strings.statusLabel(AppointmentStatus.cancelled)),
                      ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: scheme.error,
                        side: BorderSide(
                            color: scheme.error.withValues(alpha: 0.45)),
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
      ],
    ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.title,
    this.subtitle = '',
    this.leading,
  });

  final IconData icon;
  final String label;
  final String title;
  final String subtitle;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          leading ??
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: scheme.primary),
              ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
