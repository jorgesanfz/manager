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
          timeLineWidth: MediaQuery.of(context).size.width * 0.05,
          timeLineStringBuilder: (date, {secondaryDate}) => '${date.hour}:${date.minute < 10 ? '0${date.minute}' : date.minute}',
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
                ? strings.month(date.month)
                : '${strings.month(date.month)} - ${strings.month(secondaryDate.month)}',
            headerStyle: const HeaderStyle(
              headerPadding: EdgeInsets.symmetric(vertical: 2),
              headerTextStyle: TextStyle(fontSize: 20),
              rightIconVisible: false,
              leftIconVisible: false,
            ),
          ),

          /*child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back),
                  onPressed: () => ,
                ),
                Text(
                  '${startDate.day}/${startDate.month}/${startDate.year} - ${endDate.day}/${endDate.month}/${endDate.year}',
                  style: TextStyle(fontSize: 20),
                ),
                IconButton(
                  icon: Icon(Icons.arrow_forward),
                  onPressed: () => {},
                ),
              ],
            ),*/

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
