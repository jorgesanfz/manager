import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/client.dart';
import '../widgets/create_form.dart';

class CreateClientScreen extends StatelessWidget {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _lastNameController = TextEditingController();

  CreateClientScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Client'),
      ),
      body: GenericForm<Client>(
        model: Client(
          name: '',
          phone: '',
          lastName: '',
          id: Uuid().v4(),
        ),
        onSubmit: (client) async {
          Client cl = Client(
              name: _nameController.text,
              phone: _phoneController.text,
              lastName: _lastNameController.text,
              id: Uuid().v4());
          await cl.saveToDatabase();
          await client.saveToDatabase();
        },
        controllers: {
          'Name': _nameController,
          'Phone': _phoneController,
          'Last Name': _lastNameController,
        },
      ),
    );
  }
}
