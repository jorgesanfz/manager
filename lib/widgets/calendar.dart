import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/models/worker.dart';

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
          minWidth: 0, // Ensure minWidth is not negative
          maxWidth:
              MediaQuery.of(context).size.width, // Set maxWidth to screen width
          minHeight: 0, // Ensure minHeight is not negative
          maxHeight: MediaQuery.of(context)
              .size
              .height, // Set maxHeight to screen height
        ),
        child: const Material(
          child: WeekView(
              endHour: 20,
              headerStyle: HeaderStyle(),
              showHalfHours: true,
              hourIndicatorSettings: HourIndicatorSettings()),
        ),
      ),
    );
  }
}

final eventControllerProvider = Provider<EventController>((ref) => EventController());
