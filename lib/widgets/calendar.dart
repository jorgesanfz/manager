import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/models/worker.dart';
import 'package:manager/views/create_event.dart';

import '../utils/strings.dart';

class Calendar extends ConsumerWidget {
  final Worker worker;
  final strings = Strings();

  Calendar({super.key, required this.worker});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventController = ref.watch(eventControllerProvider);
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
                  CreateEventScreen(workerPhone: worker.phone, date: date),
            ),
          ),
          startHour: 7,
          endHour: 21,
          headerStyle: HeaderStyle(),
          showHalfHours: true,
          weekDayBuilder: (date) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                date.day.toString(),
                style: TextStyle(fontSize: 20),
              ),
              Text(
                ' ${strings.dayOfWeek(date.weekday)}',
                style: TextStyle(fontSize: 15),
              ),
            ],
          ),
          /*
            weekPageHeaderBuilder: (startDate, endDate) => Container(
                  color: Colors.white,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back),
                        onPressed: () => print('back'),
                      ),
                      Text(
                        '${startDate.day}/${startDate.month}/${startDate.year} - ${endDate.day}/${endDate.month}/${endDate.year}',
                        style: TextStyle(fontSize: 20),
                      ),
                      IconButton(
                        icon: Icon(Icons.arrow_forward),
                        onPressed: () => print('forward'),
                      ),
                    ],
                  ),
                ),
          hourIndicatorSettings: const HourIndicatorSettings(lineStyle: LineStyle.dashed)*/
        ),
      ),
    );
  }
}

final eventControllerProvider =
    Provider<EventController>((ref) => EventController());
