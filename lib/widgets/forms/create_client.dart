import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../models/client.dart';
import '../../utils/strings.dart';
import 'create_form.dart';

class CreateClientScreen extends StatelessWidget {
  final strings = Strings();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _lastNameController = TextEditingController();

  CreateClientScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.getTitleString('createClient')),
      ),
      body: GenericForm<Client>(
        model: Client(
          id: '',
          name: '',
          phone: '',
          lastName: '',
        ),
        onSubmit: (client) async {
          Client cl = Client(
            id: const Uuid().v4(),
            name: _nameController.text,
            phone: _phoneController.text,
            lastName: _lastNameController.text,
          );
          await cl.saveToDatabase();
        },
        controllers: {
          strings.getLangField('clientFields', 'name'): _nameController,
          strings.getLangField('clientFields', 'phone'): _phoneController,
          strings.getLangField('clientFields', 'lastName'): _lastNameController,
        },
      ),
    );
  }
}
