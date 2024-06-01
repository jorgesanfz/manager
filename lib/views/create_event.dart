import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/event.dart';
import '../widgets/weekly_calendar.dart';
import '../widgets/create_form.dart';

class CreateEventScreen extends ConsumerWidget {
  final _clientController = TextEditingController();
  final _workerController = TextEditingController();
  final _dateController = TextEditingController();
  final _durationController = TextEditingController();
  final DateTime? date;
  final String? workerPhone;

  CreateEventScreen({Key? key, this.workerPhone, this.date}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventController = ref.read(eventControllerProvider);
    print(date);
    final controllers = workerPhone == null
        ? {
            'Client Phone': _clientController,
            'Worker Phone': _workerController,
            'Duration': _durationController,
          }
        : {
            'Client Phone': _clientController,
            'Duration': _durationController,
          };

    return Scaffold(
      appBar: AppBar(
        title: Text('Create Event'),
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
            endTime: event.date.add(const Duration(hours: 1)),
          );
          print(newEvent);
          eventController.add(newEvent);
          await event.saveToDatabase();
        },
        controllers: controllers,
        dateField: date == null
            ? GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) {
                    _dateController.text = date.toString();
                  }
                },
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: _dateController,
                    decoration: const InputDecoration(
                      labelText: 'Date',
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
