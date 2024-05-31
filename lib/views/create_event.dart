import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/event.dart';
import '../widgets/create_form.dart';

class CreateEventScreen extends StatelessWidget {
  final _clientController = TextEditingController();
  final _dateController = TextEditingController();
  final _workerController = TextEditingController();
  final String workerId;

  CreateEventScreen({Key? key, required this.workerId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Worker'),
      ),
      body: GenericForm<Event>(
        model: Event(
          id: Uuid().v4(),
          workerId: workerId,
          clientPhone: '',
          date: DateTime.now(),
        ),
        onSubmit: (event) async {
          await event.saveToDatabase();
        },
        controllers: {
          'client': _clientController,
          'worker': _workerController,
          'date': _dateController,
        },
      ),
    );
  }
}
