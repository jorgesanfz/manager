import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../utils/strings.dart';
import 'generic_form.dart';
import '../../models/worker.dart';

class CreateWorkerScreen extends StatelessWidget {
  final strings = Strings();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _colorController = TextEditingController();

  CreateWorkerScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.getLangTitle('createWorker')),
      ),
      body: GenericForm<Worker>(
        model: Worker(
          id: '',
          name: '',
          phone: '',
          color: Colors.blue.value,
        ),
        onSubmit: (worker) async {
          Worker wo = Worker(
            id: const Uuid().v4(),
            name: _nameController.text,
            phone: _phoneController.text,
            color: int.parse(_colorController.text),
          );
          await wo.saveToDatabase();
        },
        controllers: {
          strings.getLangField('workerFields', 'name'): _nameController,
          strings.getLangField('workerFields', 'phone'): _phoneController,
        },
        colorField: ColorPicker(
          enableShadesSelection: false,
          pickersEnabled: const <ColorPickerType, bool>{
            ColorPickerType.primary: true,
            ColorPickerType.accent: false,
            ColorPickerType.bw: false,
            ColorPickerType.custom: false,
            ColorPickerType.wheel: false,
          },
          color: Colors.blue,
          onColorChanged: (Color color) {
            _colorController.text = color.value.toString();
          },
          heading: const Text('Color'),
        ),
      ),
    );
  }
}
