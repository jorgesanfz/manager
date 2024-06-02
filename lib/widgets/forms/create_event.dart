import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../models/event.dart';
import '../../services/worker_handler.dart';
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
    final workersProvider = ref.watch(workerHandlerProvider);
    final currentLang = Strings().currentLang;

    final controllers = {
      Strings.eventFields[currentLang]['Client'].toString(): _clientController,
      Strings.eventFields[currentLang]['Duration'].toString():
          _durationController,
    };

    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text(Strings.createEvent[Strings().currentLang]!)),
      ),
      body: GenericForm<Event>(
        model: Event(
          id: const Uuid().v4(),
          workerPhone: workerPhone ?? '',
          clientPhone: '',
          date: date ?? DateTime.now(),
          duration: const Duration(minutes: 30),
        ),
        onSubmit: (event) async {
          final newEvent = Event(
            id: event.id,
            clientPhone: _clientController.text,
            workerPhone: workerPhone ?? _workerController.text,
            date: date ?? DateTime.parse(_dateController.text),
            duration: Duration(minutes: int.parse(_durationController.text)),
            title: _clientController.text,
            startTime:
                (date ?? DateTime.parse(_dateController.text)).minute > 30
                    ? (date ?? DateTime.parse(_dateController.text))
                        .copyWith(minute: 30)
                    : (date ?? DateTime.parse(_dateController.text))
                        .copyWith(minute: 0),
            endTime: (date ?? DateTime.parse(_dateController.text)).add(
              Duration(
                minutes: int.parse(_durationController.text),
              ),
            ),
          );
          print(newEvent.toMap());
          await newEvent.saveToDatabase();
        },
        controllers: controllers,
        workerField: workerPhone == null
            ? SizedBox(
                width: 400,
                height: 400,
                child: Column(
                  children: [
                    const Text('Trabajador'),
                    CupertinoPicker(
                      itemExtent: 50,
                      onSelectedItemChanged: (index) {
                        _workerController.text = 'worker $index';
                      },
                      children: List.generate(workersProvider.workers.length,
                          (index) {
                        return Center(
                          child: Text(workersProvider.workers[index].name),
                        );
                      }),
                    ),
                  ],
                ),
              )
            : const SizedBox.shrink(),
        dateField: date == null
            ? SizedBox(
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
