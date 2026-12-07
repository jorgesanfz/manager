import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/appointment.dart';
import '../../../providers/salon_providers.dart';

class WeekScheduleGrid extends StatelessWidget {
  const WeekScheduleGrid({
    super.key,
    required this.selectedDate,
    required this.data,
    required this.workerFilterId,
    required this.currencySymbol,
    required this.strings,
    required this.onSelectDay,
    required this.onTapAppointment,
    required this.onAddForDay,
  });

  final DateTime selectedDate;
  final SalonDataState data;
  final String? workerFilterId;
  final String currencySymbol;
  final AppStrings strings;
  final void Function(DateTime day) onSelectDay;
  final void Function(Appointment appointment) onTapAppointment;
  final void Function(DateTime day) onAddForDay;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final weekStart = Formatters.startOfWeek(selectedDate);
    final days = List.generate(7, (i) => weekStart.add(Duration(days: i)));
    final today = DateTime.now();

    return LayoutBuilder(
      builder: (context, constraints) {
        final colWidth = (constraints.maxWidth / 7).clamp(145.0, 320.0);
        final needsScroll = colWidth * 7 > constraints.maxWidth;

        final row = Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final day in days)
              _buildDayColumn(
                context: context,
                day: day,
                width: needsScroll ? colWidth : constraints.maxWidth / 7,
                isToday: Formatters.isSameDay(day, today),
                isSelected: Formatters.isSameDay(day, selectedDate),
                scheme: scheme,
              ),
          ],
        );

        if (needsScroll) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: colWidth * 7,
              height: constraints.maxHeight,
              child: row,
            ),
          );
        }
        return row;
      },
    );
  }

  Widget _buildDayColumn({
    required BuildContext context,
    required DateTime day,
    required double width,
    required bool isToday,
    required bool isSelected,
    required ColorScheme scheme,
  }) {
    final dayAppointments = data.appointmentsForDay(day).where((a) {
      if (workerFilterId != null && a.workerId != workerFilterId) return false;
      return true;
    }).toList();

    final dayRevenue = dayAppointments
        .where((a) => a.status.isActive)
        .fold<double>(0, (sum, a) => sum + a.totalPrice);

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: isSelected
            ? scheme.primaryContainer.withValues(alpha: 0.16)
            : Colors.transparent,
        border: Border(right: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        children: [
          // Day Header
          InkWell(
            onTap: () => onSelectDay(day),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(
                  bottom: BorderSide(
                    color: isToday ? scheme.primary : scheme.outlineVariant,
                    width: isToday ? 2 : 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: isToday
                          ? scheme.primary
                          : (isSelected
                              ? scheme.primaryContainer
                              : scheme.surfaceContainerHigh),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${day.day}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: isToday
                            ? scheme.onPrimary
                            : (isSelected
                                ? scheme.onPrimaryContainer
                                : scheme.onSurface),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.weekdayShort(day.weekday),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                            color: isToday ? scheme.primary : scheme.onSurface,
                          ),
                        ),
                        Text(
                          dayRevenue > 0
                              ? Formatters.price(dayRevenue,
                                  symbol: currencySymbol)
                              : '—',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    iconSize: 17,
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 26, minHeight: 26),
                    onPressed: () => onAddForDay(day),
                    icon: Icon(Icons.add, color: scheme.primary),
                  ),
                ],
              ),
            ),
          ),

          // Day Appointments Stack
          Expanded(
            child: dayAppointments.isEmpty
                ? Center(
                    child: Text(
                      '—',
                      style: TextStyle(color: scheme.outline),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(6),
                    itemCount: dayAppointments.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final a = dayAppointments[index];
                      final worker = data.workerById(a.workerId);
                      final client = data.clientById(a.clientId);
                      final accent = worker?.color ?? scheme.primary;
                      final isCancelled = !a.status.isActive;

                      return InkWell(
                        onTap: () => onTapAppointment(a),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isCancelled
                                ? scheme.surfaceContainerHigh
                                : accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border(
                              left: BorderSide(
                                color: isCancelled ? scheme.outline : accent,
                                width: 3.5,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                Formatters.time(a.startTime),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: isCancelled
                                      ? scheme.onSurfaceVariant
                                      : accent,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                client?.fullName ?? a.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  decoration: isCancelled
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              Text(
                                a.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
