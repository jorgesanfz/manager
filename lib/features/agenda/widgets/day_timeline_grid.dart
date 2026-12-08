import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/salon_ui_widgets.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/worker.dart';
import '../../../providers/salon_providers.dart';

/// Custom Hair Salon Day Timeline Grid.
/// - When [multiStylistColumns] is true (Tablet with "All" stylists), each
///   active stylist gets their own side-by-side column — ideal for a salon
///   reception desk iPad/Android tablet.
/// - When [multiStylistColumns] is false (Phone or single-stylist filter),
///   renders a single timeline with automatic side-by-side overlap lanes.
class DayTimelineGrid extends StatelessWidget {
  const DayTimelineGrid({
    super.key,
    required this.date,
    required this.data,
    required this.appointments,
    required this.workers,
    required this.openHour,
    required this.closeHour,
    required this.currencySymbol,
    required this.strings,
    required this.multiStylistColumns,
    required this.selectedAppointmentId,
    required this.onAppointmentTap,
    required this.onEmptySlotTap,
    this.stagedSlot,
    this.stagedWorkerId,
    this.stagedDurationMinutes = 30,
  });

  final DateTime date;
  final SalonDataState data;
  final List<Appointment> appointments;
  final List<Worker> workers;
  final int openHour;
  final int closeHour;
  final String currencySymbol;
  final AppStrings strings;
  final bool multiStylistColumns;
  final String? selectedAppointmentId;
  final void Function(Appointment appointment) onAppointmentTap;
  final void Function(DateTime slotStart, String? workerId) onEmptySlotTap;
  final DateTime? stagedSlot;
  final String? stagedWorkerId;
  final int stagedDurationMinutes;

  static const double _hourHeight = 76.0;
  static const double _timeAxisWidth = 56.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final startHour = openHour.clamp(6, 20);
    final endHour = closeHour.clamp(startHour + 1, 23);
    final totalHours = endHour - startHour;
    final totalHeight = totalHours * _hourHeight;
    final showMulti = multiStylistColumns && workers.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableGridWidth =
            (constraints.maxWidth - _timeAxisWidth).clamp(240.0, 4000.0);
        final columnCount = showMulti ? workers.length : 1;
        final minColWidth = showMulti ? 190.0 : availableGridWidth;
        final colWidth = (availableGridWidth / columnCount)
            .clamp(minColWidth, availableGridWidth);
        final gridTotalWidth = colWidth * columnCount;

        Widget buildContent() {
          return Column(
            children: [
              // Sticky Stylist Column Headers (Tablet Multi-Stylist Mode)
              if (showMulti)
                Container(
                  height: 54,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    border: Border(
                      bottom: BorderSide(color: scheme.outlineVariant),
                    ),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: _timeAxisWidth,
                        child: Center(
                          child: Icon(
                            Icons.schedule,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      for (final w in workers)
                        Container(
                          width: colWidth,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            border: Border(
                              left: BorderSide(color: scheme.outlineVariant),
                            ),
                          ),
                          child: Row(
                            children: [
                              StylistAvatar(
                                initials: w.initials,
                                color: w.color,
                                radius: 15,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      w.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      '${appointments.where((a) => a.workerId == w.id && a.status.isActive).length} ${strings.navAgenda.toLowerCase()}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

              // Scrollable vertical timeline body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 84),
                  child: SizedBox(
                    height: totalHeight + 12,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left time labels column
                        SizedBox(
                          width: _timeAxisWidth,
                          height: totalHeight + 12,
                          child: Stack(
                            children: [
                              for (int i = 0; i <= totalHours; i++)
                                Positioned(
                                  top: i * _hourHeight - 7,
                                  left: 0,
                                  right: 8,
                                  child: Text(
                                    '${(startHour + i).toString().padLeft(2, '0')}:00',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),

                        // Columns container
                        SizedBox(
                          width: gridTotalWidth,
                          height: totalHeight + 12,
                          child: Stack(
                            children: [
                              // Hour & Half-hour horizontal lines
                              for (int i = 0; i <= totalHours; i++)
                                Positioned(
                                  top: i * _hourHeight,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    height: 1,
                                    color: scheme.outlineVariant,
                                  ),
                                ),
                              for (int i = 0; i < totalHours; i++)
                                Positioned(
                                  top: i * _hourHeight + _hourHeight / 2,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    height: 1,
                                    color: scheme.outlineVariant
                                        .withValues(alpha: 0.45),
                                  ),
                                ),

                              // Columns with tap targets + appointment blocks
                              Row(
                                children: showMulti
                                    ? [
                                        for (final w in workers)
                                          _StylistColumn(
                                            width: colWidth,
                                            height: totalHeight,
                                            date: date,
                                            startHour: startHour,
                                            hourHeight: _hourHeight,
                                            workerId: w.id,
                                            data: data,
                                            appointments: appointments
                                                .where((a) => a.workerId == w.id)
                                                .toList(),
                                            currencySymbol: currencySymbol,
                                            strings: strings,
                                            selectedAppointmentId:
                                                selectedAppointmentId,
                                            onAppointmentTap: onAppointmentTap,
                                            onEmptySlotTap: onEmptySlotTap,
                                            stagedSlot: stagedSlot,
                                            stagedWorkerId: stagedWorkerId,
                                            stagedDurationMinutes:
                                                stagedDurationMinutes,
                                          ),
                                      ]
                                    : [
                                        _StylistColumn(
                                          width: colWidth,
                                          height: totalHeight,
                                          date: date,
                                          startHour: startHour,
                                          hourHeight: _hourHeight,
                                          workerId: workers.length == 1
                                              ? workers.first.id
                                              : null,
                                          data: data,
                                          appointments: appointments,
                                          currencySymbol: currencySymbol,
                                          strings: strings,
                                          selectedAppointmentId:
                                              selectedAppointmentId,
                                          onAppointmentTap: onAppointmentTap,
                                          onEmptySlotTap: onEmptySlotTap,
                                          stagedSlot: stagedSlot,
                                          stagedWorkerId: stagedWorkerId,
                                          stagedDurationMinutes:
                                              stagedDurationMinutes,
                                        ),
                                      ],
                              ),

                              // Live "Now" horizontal line when viewing Today
                              if (Formatters.isSameDay(date, DateTime.now()))
                                _NowIndicator(
                                  startHour: startHour,
                                  endHour: endHour,
                                  hourHeight: _hourHeight,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        if (gridTotalWidth + _timeAxisWidth > constraints.maxWidth) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: gridTotalWidth + _timeAxisWidth,
              height: constraints.maxHeight,
              child: buildContent(),
            ),
          );
        }
        return buildContent();
      },
    );
  }
}

class _StylistColumn extends StatelessWidget {
  const _StylistColumn({
    required this.width,
    required this.height,
    required this.date,
    required this.startHour,
    required this.hourHeight,
    required this.workerId,
    required this.data,
    required this.appointments,
    required this.currencySymbol,
    required this.strings,
    required this.selectedAppointmentId,
    required this.onAppointmentTap,
    required this.onEmptySlotTap,
    this.stagedSlot,
    this.stagedWorkerId,
    this.stagedDurationMinutes = 30,
  });

  final double width;
  final double height;
  final DateTime date;
  final int startHour;
  final double hourHeight;
  final String? workerId;
  final SalonDataState data;
  final List<Appointment> appointments;
  final String currencySymbol;
  final AppStrings strings;
  final String? selectedAppointmentId;
  final void Function(Appointment appointment) onAppointmentTap;
  final void Function(DateTime slotStart, String? workerId) onEmptySlotTap;
  final DateTime? stagedSlot;
  final String? stagedWorkerId;
  final int stagedDurationMinutes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final laidOut = _layoutLanes(appointments);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Stack(
        children: [
          // Tap-to-create gesture detector on empty timeline space
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTapUp: (details) {
                final dy = details.localPosition.dy.clamp(0.0, height - 1);
                final rawMinutes = (dy / hourHeight * 60).floor();
                final snappedMinutes = (rawMinutes ~/ 30) * 30;
                final slotStart = DateTime(
                  date.year,
                  date.month,
                  date.day,
                  startHour,
                ).add(Duration(minutes: snappedMinutes));
                onEmptySlotTap(slotStart, workerId);
              },
            ),
          ),

          // Positioned appointment blocks
          for (final item in laidOut) _buildEventBlock(context, item),

          // Live Mineral Petrol Ghost Block for staged reservation slot!
          if (stagedSlot != null &&
              Formatters.isSameDay(stagedSlot!, date) &&
              (workerId == null ||
                  stagedWorkerId == null ||
                  workerId == stagedWorkerId))
            _buildGhostSelectionBlock(context),
        ],
      ),
    );
  }

  Widget _buildGhostSelectionBlock(BuildContext context) {
    final k = context.k;
    final startMin =
        (stagedSlot!.hour - startHour) * 60 + stagedSlot!.minute;
    final top = (startMin / 60.0) * hourHeight;
    final h = ((stagedDurationMinutes / 60.0) * hourHeight)
        .clamp(32.0, height - top);
    if (top < 0 || top >= height) return const SizedBox.shrink();

    return Positioned(
      top: top + 1,
      left: 4,
      right: 4,
      height: (h - 2).clamp(28.0, height),
      child: IgnorePointer(
        child: KineticDashedBox(
          color: k.signal,
          fillColor: k.signal.withValues(alpha: 0.16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '✓ ${Formatters.timeRange(stagedSlot!, stagedDurationMinutes)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KineticText.mono(
                    size: 11,
                    weight: FontWeight.w900,
                    color: k.signal,
                  ),
                ),
                if (h >= 46)
                  Text(
                    strings.selectedSlotTag,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KineticText.mono(
                      size: 9.5,
                      weight: FontWeight.w800,
                      color: k.ink,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEventBlock(BuildContext context, _LaidOutEvent item) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final a = item.appointment;
    final worker = data.workerById(a.workerId);
    final client = data.clientById(a.clientId);
    final accent = worker?.color ?? scheme.primary;
    final isSelected = selectedAppointmentId == a.id;
    final isCancelled = !a.status.isActive;

    final startMinutesFromOpen =
        (a.startTime.hour - startHour) * 60 + a.startTime.minute;
    final top = (startMinutesFromOpen / 60.0) * hourHeight;
    final blockHeight =
        ((a.durationMinutes / 60.0) * hourHeight).clamp(32.0, height - top);

    if (top + blockHeight < 0 || top > height) {
      return const SizedBox.shrink();
    }

    final laneWidth = (width - 8) / item.laneCount;
    final left = 4.0 + item.lane * laneWidth;

    return Positioned(
      top: top.clamp(0.0, height - 32.0) + 1.5,
      left: left,
      width: (laneWidth - 3).clamp(48.0, width),
      height: (blockHeight - 3).clamp(28.0, height),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onAppointmentTap(a),
          borderRadius: BorderRadius.circular(3),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.fromLTRB(9, 5, 7, 4),
            decoration: BoxDecoration(
              color: isCancelled
                  ? scheme.surfaceContainerHighest.withValues(alpha: 0.7)
                  : accent.withValues(alpha: isDark ? 0.25 : 0.13),
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: isSelected
                    ? accent
                    : (isCancelled
                        ? scheme.outlineVariant
                        : accent.withValues(alpha: 0.55)),
                width: isSelected ? 2 : 1.2,
              ),
            ),
            child: Stack(
              children: [
                // Left solid accent bar
                Positioned(
                  left: -9,
                  top: -5,
                  bottom: -4,
                  child: Container(
                    width: 4,
                    color: isCancelled ? scheme.outline : accent,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppTheme.statusColor(
                              a.status,
                              Theme.of(context).brightness,
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            client?.fullName ?? a.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                              decoration: isCancelled
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: isCancelled
                                  ? scheme.onSurfaceVariant
                                  : scheme.onSurface,
                            ),
                          ),
                        ),
                        if (blockHeight >= 40)
                          Text(
                            Formatters.price(a.totalPrice,
                                symbol: currencySymbol),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isCancelled
                                  ? scheme.onSurfaceVariant
                                  : accent,
                            ),
                          ),
                      ],
                    ),
                    if (blockHeight >= 46) ...[
                      const SizedBox(height: 1),
                      Text(
                        a.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (blockHeight >= 66) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${Formatters.timeRange(a.startTime, a.durationMinutes)}${workerId == null && worker != null ? ' · ${worker.name.split(' ').first}' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<_LaidOutEvent> _layoutLanes(List<Appointment> list) {
    if (list.isEmpty) return const [];
    final sorted = [...list]..sort((a, b) => a.startTime.compareTo(b.startTime));

    final List<List<Appointment>> clusters = [];
    for (final a in sorted) {
      if (clusters.isEmpty) {
        clusters.add([a]);
      } else {
        final lastCluster = clusters.last;
        final clusterEnd = lastCluster
            .map((e) => e.endTime)
            .reduce((v, e) => v.isAfter(e) ? v : e);
        if (a.startTime.isBefore(clusterEnd)) {
          lastCluster.add(a);
        } else {
          clusters.add([a]);
        }
      }
    }

    final result = <_LaidOutEvent>[];
    for (final cluster in clusters) {
      final laneEnds = <DateTime>[];
      final assignments = <(Appointment, int)>[];
      for (final a in cluster) {
        int assigned = -1;
        for (int i = 0; i < laneEnds.length; i++) {
          if (!a.startTime.isBefore(laneEnds[i])) {
            assigned = i;
            laneEnds[i] = a.endTime;
            break;
          }
        }
        if (assigned == -1) {
          assigned = laneEnds.length;
          laneEnds.add(a.endTime);
        }
        assignments.add((a, assigned));
      }
      final laneCount = laneEnds.length;
      for (final (a, lane) in assignments) {
        result.add(_LaidOutEvent(a, lane, laneCount));
      }
    }
    return result;
  }
}

class _LaidOutEvent {
  const _LaidOutEvent(this.appointment, this.lane, this.laneCount);

  final Appointment appointment;
  final int lane;
  final int laneCount;
}

class _NowIndicator extends StatelessWidget {
  const _NowIndicator({
    required this.startHour,
    required this.endHour,
    required this.hourHeight,
  });

  final int startHour;
  final int endHour;
  final double hourHeight;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    if (now.hour < startHour || now.hour >= endHour) {
      return const SizedBox.shrink();
    }
    final minutes = (now.hour - startHour) * 60 + now.minute;
    final top = (minutes / 60.0) * hourHeight;
    final color = Theme.of(context).colorScheme.secondary;

    return Positioned(
      top: top - 4,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            Expanded(
              child: Container(height: 1.8, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
