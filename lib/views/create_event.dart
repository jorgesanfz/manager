import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/event.dart';
import '../widgets/calendar.dart';
import '../widgets/create_form.dart';

class CreateEventScreen extends ConsumerWidget {
  final _clientController = TextEditingController();
  final _workerController = TextEditingController();
  final _dateController = TextEditingController();
  final DateTime? date;
  final String workerPhone;

  CreateEventScreen({Key? key, required this.workerPhone, this.date})
      : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventController = ref.read(eventControllerProvider);
    print(date);

    return Scaffold(
      appBar: AppBar(
        title: Text('Create Event'),
      ),
      body: GenericForm<Event>(
        model: Event(
          id: Uuid().v4(),
          workerPhone: workerPhone,
          clientPhone: '',
          date: DateTime.now(),
        ),
        onSubmit: (event) async {
          print(event);
          eventController.add(
              CalendarEventData(title: event.clientPhone, date: event.date));
          await event.saveToDatabase();
        },
        controllers: {
          'client': _clientController,
          'worker': _workerController,
          //'date': _dateController,
        },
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
