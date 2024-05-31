import 'package:flutter/material.dart';
import '../models/worker.dart';
import '../services/worker_handler.dart';
import 'package:uuid/uuid.dart';

class CreateWorkerScreen extends StatefulWidget {
  const CreateWorkerScreen({Key? key}) : super(key: key);

  @override
  _CreateWorkerScreenState createState() => _CreateWorkerScreenState();
}

class _CreateWorkerScreenState extends State<CreateWorkerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Worker'),
      ),
      body: Form(
        key: _formKey,
        child: Center(
          child: SizedBox(
            width: MediaQuery.of(context).size.width / 1.5,
            child: Column(
              children: <Widget>[
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, pon un nombre';
                    }
                    return null;
                  },
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      await WorkerHandler.instance.insertWorker(
                        Worker(
                          name: _nameController.text,
                          id: Uuid().v4(),
                        ),
                      );
                      Navigator.pop(context, true);
                    }
                  },
                  child: const Text('Submit'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
