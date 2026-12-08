import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/salon_providers.dart';

/// Single-source-of-truth Date Picker owned by the Calendar pane.
/// Displays a 2-week horizon by default (or expands to a full Month grid)
/// with live Mineral Petrol occupancy bars and smart duration-fit indicators
/// driven by the treatments currently selected in the Quick-Pad.
class KineticOccupancyCalendar extends StatelessWidget {
  const KineticOccupancyCalendar({
    super.key,
    required this.selectedDate,
    required this.expandedMonth,
    required this.data,
    required this.openHour,
    required this.closeHour,
    required this.requiredDurationMinutes,
    required this.workerFilterId,
    required this.strings,
    required this.isTablet,
    required this.onSelectDate,
    required this.onToggleExpanded,
    required this.onShiftPeriod,
    required this.onGoToday,
  });

  final DateTime selectedDate;
  final bool expandedMonth;
  final SalonDataState data;
  final int openHour;
  final int closeHour;
  final int requiredDurationMinutes;
  final String? workerFilterId;
  final AppStrings strings;
  final bool isTablet;
  final ValueChanged<DateTime> onSelectDate;
  final VoidCallback onToggleExpanded;
  final ValueChanged<int> onShiftPeriod;
  final VoidCallback onGoToday;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);
    final isTodaySelected = Formatters.isSameDay(selectedDate, todayNorm);

    // Build visible days:
    // - Collapsed on Tablet: 14 days (2 rows of 7 starting Monday of selectedDate's week)
    // - Collapsed on Phone: 7 days (1 row of 7, toggleable to full Month!)
    // - Expanded (both): Full month grid padded to Monday..Sunday
    final List<DateTime> gridDays;
    if (expandedMonth) {
      final firstOfMonth = DateTime(selectedDate.year, selectedDate.month, 1);
      final gridStart = firstOfMonth
          .subtract(Duration(days: firstOfMonth.weekday - 1));
      final lastOfMonth = DateTime(selectedDate.year, selectedDate.month + 1, 0);
      final totalDays = lastOfMonth.difference(gridStart).inDays + 1;
      final paddedCount = ((totalDays + 6) ~/ 7) * 7;
      gridDays =
          List.generate(paddedCount, (i) => gridStart.add(Duration(days: i)));
    } else {
      final weekStart = Formatters.startOfWeek(selectedDate);
      final count = isTablet ? 14 : 7;
      gridDays = List.generate(count, (i) => weekStart.add(Duration(days: i)));
    }

    final rows = gridDays.length ~/ 7;

    return Container(
      key: const Key('kinetic_occupancy_calendar'),
      padding: EdgeInsets.fromLTRB(
        isTablet ? 16 : 12,
        10,
        isTablet ? 16 : 12,
        10,
      ),
      decoration: BoxDecoration(
        color: k.panel,
        border: Border(bottom: BorderSide(color: k.softLine, width: 1.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top strip: Month label + prev/next + Today + 2W/Month toggle + duration fit legend
          Row(
            children: [
              InkWell(
                onTap: () => onShiftPeriod(-1),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: k.bg,
                    border: Border.all(color: k.softLine, width: 1.2),
                  ),
                  child: Icon(Icons.chevron_left, size: 16, color: k.ink),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: InkWell(
                  onTap: onToggleExpanded,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            isTablet
                                ? strings
                                    .formatMonthYear(selectedDate)
                                    .toUpperCase()
                                : '${strings.monthFull(selectedDate.month).substring(0, 3).toUpperCase()} ${selectedDate.year}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KineticText.mono(
                              size: 11.5,
                              weight: FontWeight.w900,
                              color: k.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          expandedMonth
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          size: 16,
                          color: k.signal,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () => onShiftPeriod(1),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: k.bg,
                    border: Border.all(color: k.softLine, width: 1.2),
                  ),
                  child: Icon(Icons.chevron_right, size: 16, color: k.ink),
                ),
              ),
              const SizedBox(width: 8),
              // Active treatment fit badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: k.signal.withValues(alpha: isDark ? 0.16 : 0.09),
                  border: Border.all(
                      color: k.signal.withValues(alpha: 0.4), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 5, height: 5, color: k.signal),
                    const SizedBox(width: 4),
                    Text(
                      isTablet
                          ? '${strings.fitsSlot} ${Formatters.duration(requiredDurationMinutes).toUpperCase()}'
                          : Formatters.duration(requiredDurationMinutes)
                              .toUpperCase(),
                      style: KineticText.mono(
                        size: 9.5,
                        weight: FontWeight.w900,
                        color: k.signal,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              if (!isTodaySelected) ...[
                InkWell(
                  onTap: onGoToday,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                    decoration: BoxDecoration(
                      color: k.bg,
                      border: Border.all(color: k.softLine, width: 1.2),
                    ),
                    child: Text(
                      strings.today.toUpperCase(),
                      style: KineticText.mono(
                        size: 10,
                        weight: FontWeight.w900,
                        color: k.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              InkWell(
                key: const Key('toggle_month_calendar_btn'),
                onTap: onToggleExpanded,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  decoration: BoxDecoration(
                    color: expandedMonth ? k.signal : k.bg,
                    border: Border.all(
                      color: expandedMonth ? k.signal : k.softLine,
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    expandedMonth
                        ? strings.twoWeeksLabel
                        : strings.monthViewToggle,
                    style: KineticText.mono(
                      size: 10,
                      weight: FontWeight.w900,
                      color: expandedMonth ? k.onSignal : k.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Weekday Header Row (Mon .. Sun)
          Row(
            children: List.generate(7, (i) {
              return Expanded(
                child: Text(
                  strings.weekdayShort(i + 1).toUpperCase(),
                  textAlign: TextAlign.center,
                  style: KineticText.mono(
                    size: 9.5,
                    weight: FontWeight.w800,
                    color: k.muted,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 4),

          // 1-Week / 2-Week / Full-Month Occupancy Grid
          for (int r = 0; r < rows; r++) ...[
            if (r > 0) const SizedBox(height: 4),
            Row(
              children: List.generate(7, (c) {
                final day = gridDays[r * 7 + c];
                final isSelected = Formatters.isSameDay(day, selectedDate);
                final isToday = Formatters.isSameDay(day, todayNorm);
                final inCurrentMonth =
                    !expandedMonth || day.month == selectedDate.month;

                final occupancy = data.dayOccupancy(
                  day: day,
                  openHour: openHour,
                  closeHour: closeHour,
                  workerId: workerFilterId,
                );
                final hasFit = data
                    .findFreeGaps(
                      day: day,
                      openHour: openHour,
                      closeHour: closeHour,
                      workerId: workerFilterId,
                      minDurationMinutes: requiredDurationMinutes,
                    )
                    .isNotEmpty;

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: c == 6 ? 0 : 4),
                    child: InkWell(
                      key: Key('cal_day_${day.year}_${day.month}_${day.day}'),
                      onTap: () => onSelectDate(day),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 110),
                        height: expandedMonth ? 38 : 44,
                        padding: const EdgeInsets.fromLTRB(4, 4, 4, 3),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? k.signal
                              : (isToday
                                  ? k.signal.withValues(
                                      alpha: isDark ? 0.16 : 0.09)
                                  : (hasFit
                                      ? k.bg
                                      : k.softLine.withValues(alpha: 0.3))),
                          border: Border.all(
                            color: isSelected
                                ? k.signal
                                : (isToday
                                    ? k.signal.withValues(alpha: 0.7)
                                    : k.softLine),
                            width: isSelected || isToday ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  day.day.toString().padLeft(2, '0'),
                                  style: KineticText.mono(
                                    size: expandedMonth ? 11.5 : 12.5,
                                    weight: isSelected || isToday
                                        ? FontWeight.w900
                                        : FontWeight.w800,
                                    color: isSelected
                                        ? k.onSignal
                                        : (!inCurrentMonth
                                            ? k.muted.withValues(alpha: 0.45)
                                            : (hasFit ? k.ink : k.muted)),
                                  ),
                                ),
                                if (hasFit && inCurrentMonth) ...[
                                  const SizedBox(width: 3),
                                  Container(
                                    width: 4.5,
                                    height: 4.5,
                                    color: isSelected ? k.onSignal : k.signal,
                                  ),
                                ],
                              ],
                            ),
                            // Occupancy bar
                            Container(
                              height: 3.5,
                              width: double.infinity,
                              color: isSelected
                                  ? k.onSignal.withValues(alpha: 0.25)
                                  : k.softLine.withValues(alpha: 0.65),
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: occupancy,
                                child: Container(
                                  color: isSelected
                                      ? k.onSignal
                                      : k.signal.withValues(
                                          alpha: occupancy > 0.75 ? 1.0 : 0.65),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }
}
