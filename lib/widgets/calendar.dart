import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/models/worker.dart';
import 'package:manager/views/create_event.dart';

class Calendar extends ConsumerWidget {
  final Worker worker;

  const Calendar({super.key, required this.worker});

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
            endHour: 20,
            headerStyle: HeaderStyle(),
            showHalfHours: true,
            hourIndicatorSettings: HourIndicatorSettings()),
      ),
    );
  }
}

final eventControllerProvider =
    Provider<EventController>((ref) => EventController());
