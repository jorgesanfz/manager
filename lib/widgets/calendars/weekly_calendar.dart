import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/models/worker.dart';
import 'package:manager/services/events_handler.dart';
import 'package:manager/widgets/forms/create_event.dart';

import '../../utils/strings.dart';

class Calendar extends ConsumerWidget {
  final Worker worker;
  final strings = Strings();

  Calendar({super.key, required this.worker});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventController = ref.watch(eventControllerProvider);
    final theme = Theme.of(context);
    EventsHandler.instance
        .retrieveEvents()
        .then((value) => eventController.addAll(value
            .map(
              (e) => CalendarEventData(
                date: e.date.withoutTime,
                startTime: e.date,
                endTime: e.date.add(e.duration),
                title: e.title ?? e.clientPhone,
                description: e.description,
                color: Color(e.color!),
              ),
            )
            .toList()));

    return CalendarControllerProvider(
      controller: eventController,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 0,
          maxWidth: MediaQuery.of(context).size.width,
          minHeight: 0,
          maxHeight: MediaQuery.of(context).size.height,
        ),
        child: WeekView(
          onEventTap: (events, date) => print(events),
          onDateTap: (date) => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  CreateEventWidget(worker: worker, date: date),
            ),
          ),
          startHour: 7,
          endHour: 21,
          showHalfHours: true,
          timeLineWidth: MediaQuery.of(context).size.width * 0.05,
          timeLineStringBuilder: (date, {secondaryDate}) =>
              '${date.hour}:${date.minute < 10 ? '0${date.minute}' : date.minute}',
          heightPerMinute: 1.5,
          weekDayBuilder: (date) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  date.day.toString(),
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              Expanded(
                child: Text(
                  ' ${strings.dayOfWeek(date.weekday)}',
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            ],
          ),
          weekPageHeaderBuilder: (startDate, endDate) => WeekPageHeader(
            startDate: startDate,
            endDate: endDate,
            headerStringBuilder: (date, {secondaryDate}) => date.month ==
                    secondaryDate!.month
                ? strings.month(date.month).toLowerCase()
                : '${strings.month(date.month).toLowerCase()} - ${strings.month(secondaryDate.month).toLowerCase()}',
            headerStyle: HeaderStyle(
              headerPadding: const EdgeInsets.symmetric(vertical: 5),
              headerTextStyle: theme.textTheme.headlineSmall,
              rightIconVisible: false,
              leftIconVisible: false,
              titleAlign: TextAlign.center,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant,
              ),
            ),
          ),
          hourIndicatorSettings: HourIndicatorSettings(
            color: Theme.of(context).primaryColor.withOpacity(0.25),
          ),
          halfHourIndicatorSettings: HourIndicatorSettings(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
          ),
          liveTimeIndicatorSettings: LiveTimeIndicatorSettings(
            color: Theme.of(context).primaryColor.withBlue(250),
          ),
        ),
      ),
    );
  }
}

final eventControllerProvider =
    Provider<EventController>((ref) => EventController());
