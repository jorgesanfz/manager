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
    this.stagedSlot,
    this.stagedWorkerId,
    this.requiredDurationMinutes = 30,
    this.nextFittingGap,
    this.onJumpToNextFit,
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
  final DateTime? stagedSlot;
  final String? stagedWorkerId;
  final int requiredDurationMinutes;
  final FreeGap? nextFittingGap;
  final ValueChanged<FreeGap>? onJumpToNextFit;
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

    // Merge appointments + up to 5 fitting free gaps chronologically
    final limitedGaps = freeGaps.take(isPhone ? 4 : 5).toList();
    final entries = <_MatrixEntry>[
      for (final a in appointments)
        _MatrixEntry(time: a.startTime, appointment: a),
      for (final g in limitedGaps) _MatrixEntry(time: g.startTime, gap: g),
    ]..sort((a, b) => a.time.compareTo(b.time));

    final showNoFitBanner =
        freeGaps.isEmpty && nextFittingGap != null && onJumpToNextFit != null;

    if (entries.isEmpty && !showNoFitBanner) {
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
      itemCount: entries.length + 1 + (showNoFitBanner ? 1 : 0),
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
                '${freeGaps.length} ${strings.fitsSlot} ${Formatters.duration(requiredDurationMinutes).toUpperCase()}',
                style: KineticText.mono(
                  size: 10.5,
                  weight: FontWeight.w800,
                  color: freeGaps.isNotEmpty ? k.signal : k.muted,
                ),
              ),
            ],
          );
        }

        if (showNoFitBanner && index == 1) {
          final nf = nextFittingGap!;
          final nfWorker =
              nf.workerId != null ? data.workerById(nf.workerId!) : null;
          final nfMonth = strings
              .monthFull(nf.startTime.month)
              .substring(0, 3)
              .toUpperCase();
          return KineticDashedBox(
            color: k.signal,
            onTap: () => onJumpToNextFit!(nf),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.noFitToday.toUpperCase(),
                          style: KineticText.mono(
                            size: 11,
                            weight: FontWeight.w900,
                            color: k.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${strings.weekdayShort(nf.startTime.weekday).toUpperCase()} ${nf.startTime.day.toString().padLeft(2, '0')} $nfMonth · ${Formatters.time(nf.startTime)}${nfWorker != null ? ' · ${nfWorker.name.split(' ').first.toUpperCase()}' : ''}',
                          style: KineticText.mono(
                            size: 11.5,
                            weight: FontWeight.w800,
                            color: k.signal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                    color: k.signal,
                    child: Text(
                      '${strings.jumpNextFit} →',
                      style: KineticText.mono(
                        size: 10,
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

        final entryIdx = index - 1 - (showNoFitBanner ? 1 : 0);
        final entry = entries[entryIdx];
        if (entry.gap != null) {
          final g = entry.gap!;
          final worker =
              g.workerId != null ? data.workerById(g.workerId!) : null;
          final isStaged = stagedSlot != null &&
              stagedSlot!.year == g.startTime.year &&
              stagedSlot!.month == g.startTime.month &&
              stagedSlot!.day == g.startTime.day &&
              stagedSlot!.hour == g.startTime.hour &&
              stagedSlot!.minute == g.startTime.minute &&
              (stagedWorkerId == null ||
                  g.workerId == null ||
                  stagedWorkerId == g.workerId);

          if (isStaged) {
            return Material(
              color: k.signal,
              child: InkWell(
                onTap: () => onTapGap(g),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  child: Row(
                    children: [
                      Icon(Icons.check_box, size: 15, color: k.onSignal),
                      const SizedBox(width: 8),
                      Text(
                        Formatters.time(g.startTime),
                        style: KineticText.mono(
                          size: 13.5,
                          weight: FontWeight.w900,
                          color: k.onSignal,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${strings.selectedSlotTag}${worker != null ? ' · ${worker.name.split(' ').first.toUpperCase()}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KineticText.mono(
                            size: 11.5,
                            weight: FontWeight.w900,
                            color: k.onSignal,
                          ),
                        ),
                      ),
                      Text(
                        Formatters.duration(requiredDurationMinutes)
                            .toUpperCase(),
                        style: KineticText.mono(
                          size: 11,
                          weight: FontWeight.w900,
                          color: k.onSignal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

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
          // Mineral Petrol Tinted NOW Focus Block (no harsh black slab!)
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return Material(
            color: k.panel,
            child: InkWell(
              onTap: () => onTapAppointment(a),
              child: Container(
                decoration: BoxDecoration(
                  color: k.signal.withValues(alpha: isDark ? 0.16 : 0.08),
                  border: Border.all(
                    color: k.signal,
                    width: isSelected ? 2.5 : 1.8,
                  ),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(width: 5, color: k.signal),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(13),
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
                                      color: k.signal,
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          (client?.fullName ?? a.title)
                                              .toUpperCase(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: KineticText.mono(
                                            size: 15,
                                            weight: FontWeight.w900,
                                            color: k.ink,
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
                                            color: k.muted,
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
                                          color: k.panel,
                                          border: Border.all(
                                              color: k.signal, width: 1.5),
                                        ),
                                        child: Text(
                                          '${strings.statusLabel(a.status.nextStatus!).toUpperCase()} →',
                                          style: KineticText.mono(
                                            size: 10,
                                            weight: FontWeight.w900,
                                            color: k.signal,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (client != null &&
                                  client.hairNotes.isNotEmpty) ...[
                                const SizedBox(height: 9),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.only(top: 8),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                        color: k.signal.withValues(alpha: 0.28),
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    client.hairNotes,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: k.ink.withValues(alpha: 0.82),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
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
