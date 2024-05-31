import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:manager/models/worker.dart';

class Calendar extends StatefulWidget {
  const Calendar({Key? key, required Worker worker}) : super(key: key);

  @override
  _CalendarState createState() => _CalendarState();
}

class _CalendarState extends State<Calendar> {
  @override
  Widget build(BuildContext context) {
    return CalendarControllerProvider(
      controller: EventController(),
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
