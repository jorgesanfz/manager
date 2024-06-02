import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'dart:ui';

import 'create_form.dart';
import '../../models/worker.dart';

class CreateWorkerScreen extends StatelessWidget {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _colorController = TextEditingController();

  CreateWorkerScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Worker'),
      ),
      body: GenericForm<Worker>(
        model: Worker(
          name: '',
          id: Uuid().v4(),
          phone: '',
          color: Colors.blue,
        ),
        onSubmit: (worker) async {
          Worker wo = Worker(
              name: _nameController.text,
              id: Uuid().v4(),
              phone: _phoneController.text,
              color: Color(int.parse(_colorController.text)));
          await wo.saveToDatabase();
        },
        controllers: {
          'Name': _nameController,
          'Phone': _phoneController,
        },
      ),
    );
  }
}
