import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/salon_ui_widgets.dart';
import '../../../data/models/appointment.dart';
import '../../../providers/salon_providers.dart';

/// High-contrast KINETIC MONO Swiss Schedule Matrix.
/// Interleaves appointments with detected open free gaps ("+ RESERVAR") and
/// spotlights the current active booking in stark solid-ink inversion ("NOW").
class KineticScheduleMatrix extends StatelessWidget {
  const KineticScheduleMatrix({
    super.key,
    required this.date,
    required this.data,
    required this.appointments,
    required this.freeGaps,
    required this.currencySymbol,
    required this.strings,
    required this.selectedAppointmentId,
    required this.onTapAppointment,
    required this.onTapGap,
    required this.onQuickAdvance,
    this.isPhone = false,
  });

  final DateTime date;
  final SalonDataState data;
  final List<Appointment> appointments;
  final List<FreeGap> freeGaps;
  final String currencySymbol;
  final AppStrings strings;
  final String? selectedAppointmentId;
  final ValueChanged<Appointment> onTapAppointment;
  final ValueChanged<FreeGap> onTapGap;
  final ValueChanged<Appointment> onQuickAdvance;
  final bool isPhone;

  @override
  Widget build(BuildContext context) {
    final k = context.k;

    // Pick the single highlighted "NOW" appointment (prefer inProgress, else first upcoming active)
    final activeAppts = appointments.where((a) => a.status.isActive).toList();
    Appointment? nowAppt;
    for (final a in activeAppts) {
      if (a.status == AppointmentStatus.inProgress) {
        nowAppt = a;
        break;
      }
    }
    nowAppt ??= activeAppts.isNotEmpty
        ? activeAppts.firstWhere(
            (a) => a.status != AppointmentStatus.completed,
            orElse: () => activeAppts.first,
          )
        : null;

    // Merge appointments + up to 4 most useful free gaps chronologically
    final limitedGaps = freeGaps.take(isPhone ? 3 : 4).toList();
    final entries = <_MatrixEntry>[
      for (final a in appointments)
        _MatrixEntry(time: a.startTime, appointment: a),
      for (final g in limitedGaps) _MatrixEntry(time: g.startTime, gap: g),
    ]..sort((a, b) => a.time.compareTo(b.time));

    if (entries.isEmpty) {
      return EmptyStateCard(
        icon: Icons.schedule,
        title: strings.noAppointmentsDay,
        subtitle: strings.tapToBookHint,
      );
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        isPhone ? 14 : 16,
        isPhone ? 10 : 12,
        isPhone ? 14 : 16,
        isPhone ? 24 : 24,
      ),
      itemCount: entries.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TIMETABLE · ${activeAppts.length} ${strings.navAgenda.toUpperCase()}',
                style: KineticText.mono(
                  size: 10.5,
                  weight: FontWeight.w800,
                  color: k.muted,
                  letterSpacing: 0.6,
                ),
              ),
              Text(
                '${data.workers.where((w) => w.active).length} ${strings.activeStylists.toUpperCase()}',
                style: KineticText.mono(
                  size: 10.5,
                  weight: FontWeight.w800,
                  color: k.muted,
                ),
              ),
            ],
          );
        }

        final entry = entries[index - 1];
        if (entry.gap != null) {
          final g = entry.gap!;
          final worker =
              g.workerId != null ? data.workerById(g.workerId!) : null;
          return KineticDashedBox(
            color: k.signal,
            onTap: () => onTapGap(g),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Row(
                children: [
                  Text(
                    Formatters.time(g.startTime),
                    style: KineticText.mono(
                      size: 13.5,
                      weight: FontWeight.w900,
                      color: k.signal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${strings.freeSlot}${worker != null ? ' · ${worker.name.split(' ').first.toUpperCase()}' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KineticText.mono(
                        size: 12,
                        weight: FontWeight.w800,
                        color: k.signal,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    color: k.signal,
                    child: Text(
                      '+ ${Formatters.duration(g.durationMinutes).toUpperCase()}',
                      style: KineticText.mono(
                        size: 10.5,
                        weight: FontWeight.w900,
                        color: k.onSignal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final a = entry.appointment!;
        final client = data.clientById(a.clientId);
        final worker = data.workerById(a.workerId);
        final isNow = nowAppt?.id == a.id;
        final isSelected = selectedAppointmentId == a.id;
        final isCancelled = !a.status.isActive;

        if (isNow) {
          // Stark Inverted Solid-Ink NOW Hero Block
          return Material(
            color: k.ink,
            child: InkWell(
              onTap: () => onTapAppointment(a),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected ? k.signal : k.ink,
                    width: isSelected ? 2 : 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          color: k.signal,
                          child: Text(
                            '${strings.nowLabel} · ${Formatters.timeRange(a.startTime, a.durationMinutes)}',
                            style: KineticText.mono(
                              size: 10.5,
                              weight: FontWeight.w900,
                              color: k.onSignal,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          Formatters.price(a.totalPrice,
                              symbol: currencySymbol),
                          style: KineticText.mono(
                            size: 15,
                            weight: FontWeight.w900,
                            color: k.bg,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (client?.fullName ?? a.title).toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: KineticText.mono(
                                  size: 15.5,
                                  weight: FontWeight.w900,
                                  color: k.bg,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${a.title.toUpperCase()}${worker != null ? ' · ${worker.name.split(' ').first.toUpperCase()}' : ''}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: KineticText.mono(
                                  size: 11,
                                  weight: FontWeight.w700,
                                  color: k.bg.withValues(alpha: 0.78),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (a.status.nextStatus != null) ...[
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => onQuickAdvance(a),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 6),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: k.bg.withValues(alpha: 0.55),
                                    width: 1.2),
                              ),
                              child: Text(
                                '${strings.statusLabel(a.status.nextStatus!).toUpperCase()} →',
                                style: KineticText.mono(
                                  size: 10,
                                  weight: FontWeight.w900,
                                  color: k.bg,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (client != null && client.hairNotes.isNotEmpty) ...[
                      const SizedBox(height: 9),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                                color: k.bg.withValues(alpha: 0.2)),
                          ),
                        ),
                        child: Text(
                          client.hairNotes,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: k.bg.withValues(alpha: 0.84),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }

        // Standard Crisp Swiss Timetable Row
        return Material(
          color: k.panel,
          child: InkWell(
            onTap: () => onTapAppointment(a),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isSelected ? k.signal : k.softLine,
                  width: isSelected ? 2 : 1.5,
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 50,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Formatters.time(a.startTime),
                          style: KineticText.mono(
                            size: 13.5,
                            weight: FontWeight.w900,
                            color: isCancelled ? k.muted : k.ink,
                          ),
                        ),
                        Text(
                          Formatters.duration(a.durationMinutes).toUpperCase(),
                          style: KineticText.mono(
                            size: 9.5,
                            weight: FontWeight.w700,
                            color: k.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 3.5,
                    height: 36,
                    margin: const EdgeInsets.only(right: 11),
                    color: isCancelled
                        ? k.softLine
                        : (worker?.color ?? k.signal),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (client?.fullName ?? a.title).toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KineticText.mono(
                            size: 12.5,
                            weight: FontWeight.w900,
                            color: isCancelled ? k.muted : k.ink,
                            decoration: isCancelled
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${a.title}${worker != null ? ' · ${worker.name.split(' ').first}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.5, color: k.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        Formatters.price(a.totalPrice, symbol: currencySymbol),
                        style: KineticText.mono(
                          size: 13.5,
                          weight: FontWeight.w900,
                          color: isCancelled ? k.muted : k.ink,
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
        );
      },
    );
  }
}

class _MatrixEntry {
  const _MatrixEntry({required this.time, this.appointment, this.gap});

  final DateTime time;
  final Appointment? appointment;
  final FreeGap? gap;
}
