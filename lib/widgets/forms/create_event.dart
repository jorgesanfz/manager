import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '/models/event.dart';
import '/models/worker.dart';
import '/services/worker_handler.dart';
import '/utils/strings.dart';
import 'generic_form.dart';

class CreateEventWidget extends ConsumerWidget {
  final strings = Strings();

  final _clientController = TextEditingController();
  final _workerController = TextEditingController();
  final _dateController = TextEditingController();
  final _durationController = TextEditingController();
  final _titleController = TextEditingController();
  final Worker? worker;
  final DateTime? date;

  CreateEventWidget({Key? key, this.worker, this.date}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workersProvider = ref.watch(workerHandlerProvider);

    final controllers = {
      strings.getLangField('eventFields', 'client'): _clientController,
      strings.getLangField('eventFields', 'duration'): _durationController,
      strings.getLangField('eventFields', 'title'): _titleController,
    };

    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text(Strings.createEvent[Strings().currentLang]!)),
      ),
      body: GenericForm<Event>(
        model: Event(
          id: const Uuid().v4(),
          clientPhone: '',
          workerPhone: worker?.phone ?? '',
          date: date ?? DateTime.now(),
          duration: const Duration(minutes: 30),
          color: worker?.color ?? Colors.blue.value,
          title: '',
        ),
        onSubmit: (event) async {
          final newEvent = Event(
            id: event.id,
            clientPhone: _clientController.text,
            workerPhone: worker?.phone ?? _workerController.text,
            date: date ?? DateTime.parse(_dateController.text),
            duration: Duration(minutes: int.parse(_durationController.text)),
            title: _titleController.text,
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
            color: event.color,
          );
          print(newEvent.color);
          await newEvent.saveToDatabase();
        },
        controllers: controllers,
        workerField: worker == null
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
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
