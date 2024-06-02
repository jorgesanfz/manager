import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../models/event.dart';
import '../../utils/strings.dart';
import '../calendars/weekly_calendar.dart';
import 'create_form.dart';

class CreateEventWidget extends ConsumerWidget {
  final _clientController = TextEditingController();
  final _workerController = TextEditingController();
  final _dateController = TextEditingController();
  final _durationController = TextEditingController();
  final DateTime? date;
  final String? workerPhone;

  CreateEventWidget({Key? key, this.workerPhone, this.date}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventController = ref.read(eventControllerProvider);
    final currentLang = Strings().currentLang;

    final controllersOg = {
      Strings.eventFields[currentLang]['Client'].toString(): _clientController,
      Strings.eventFields[currentLang]['Duration'].toString():
          _durationController,
      Strings.eventFields[currentLang]['Worker'].toString(): _workerController,
    };

    print(date);

    final controllers = workerPhone == null
        ? controllersOg
        : {
            Strings.eventFields[currentLang]['Client'].toString():
                _clientController,
            Strings.eventFields[currentLang]['Duration'].toString():
                _durationController,
          };

    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text(Strings.createEvent[Strings().currentLang]!)),
      ),
      body: GenericForm<Event>(
        model: Event(
          id: Uuid().v4(),
          workerPhone: workerPhone ?? '',
          clientPhone: '',
          date: date ?? DateTime.now(),
          duration: const Duration(minutes: 30),
        ),
        onSubmit: (event) async {
          print(event.date);
          final newEvent = CalendarEventData(
            title: event.clientPhone,
            date: date ?? event.date,
            startTime: event.date,
            endTime: event.date.add(Duration(minutes: event.duration.inMinutes)),
          );
          print(newEvent);
          eventController.add(newEvent);
          await event.saveToDatabase();
        },
        controllers: controllers,
        dateField: date == null
            ? Container(
                width: 400,
                height: 400,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.dateAndTime,
                  initialDateTime: DateTime.now().copyWith(
                    minute: DateTime.now().minute > 30 ? 0 : 30,
                    second: 0,
                    millisecond: 0,
                  ),
                  onDateTimeChanged: (dateTime) {
                    _dateController.text = dateTime.toString();
                  },
                  use24hFormat: true,
                  minuteInterval: 30,
                ))
            : const SizedBox.shrink(),
      ),
    );
  }
}
