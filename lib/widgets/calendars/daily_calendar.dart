import 'package:flutter/material.dart';
import 'package:calendar_view/calendar_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/forms/create_event.dart';
import '../../services/events_handler.dart';
import '../../utils/strings.dart';
import '../../models/event.dart';

class DayCalendar extends ConsumerStatefulWidget {
  const DayCalendar({Key? key}) : super(key: key);

  @override
  _DayCalendarState createState() => _DayCalendarState();
}

class _DayCalendarState extends ConsumerState {
  final strings = Strings();
  final eventHandler = EventsHandler.instance;
  final eventController = EventController();

  @override
  void initState() {
    super.initState();
    eventHandler.initEvents();
  }

  CalendarEventData _createCalendarEvent(Event e) {
    return CalendarEventData(
      date: e.date.withoutTime,
      startTime: e.date,
      endTime: e.date.add(e.duration),
      title: e.title ?? e.clientPhone,
      description: e.description,
      color: Color(e.color!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = ref.watch(eventsHandlerProvider);
    if (!eventProvider.eventsLoaded) {
      return const Center(child: CircularProgressIndicator());
    }
    eventController
        .addAll(eventProvider.events.map(_createCalendarEvent).toList());

    return CalendarControllerProvider(
      controller: eventController,
      child: Scaffold(
          body: Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.background,
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20), topRight: Radius.circular(20)),
            ),
            child: DayView(
              onDateTap: (date) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => CreateEventWidget(date: date),
                  ),
                );
              },
              onEventTap: (events, date) => print(events),
              startHour: 7,
              endHour: 21,
              showHalfHours: true,
              timeLineWidth: MediaQuery.of(context).size.width * 0.05,
              timeStringBuilder: (date, {secondaryDate}) =>
                  '${date.hour}:${date.minute < 10 ? '0${date.minute}' : date.minute}',
              heightPerMinute: 1.5,
              hourIndicatorSettings: HourIndicatorSettings(
                color: Theme.of(context).primaryColor.withOpacity(0.25),
              ),
              halfHourIndicatorSettings: HourIndicatorSettings(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
              ),
              liveTimeIndicatorSettings: LiveTimeIndicatorSettings(
                color: Theme.of(context).primaryColor.withBlue(250),
              ),
              dayTitleBuilder: (date) {
                return DayPageHeader(
                    date: date,
                    dateStringBuilder: (date, {secondaryDate}) =>
                        '${strings.dayOfWeek(date.weekday)}, ${date.day} de ${strings.month(date.month)} de ${date.year}',
                    headerStyle: HeaderStyle(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondary,
                        borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20)),
                      ),
                      headerTextStyle: TextStyle(
                        color: Theme.of(context).colorScheme.onSecondary,
                        fontSize: 20,
                      ),
                      headerPadding: const EdgeInsets.all(10),
                      leftIconVisible: false,
                      rightIconVisible: false,
                    ));
              },
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => CreateEventWidget(),
                ),
              );
            },
            child: const Icon(Icons.add),
          )),
    );
  }
}
