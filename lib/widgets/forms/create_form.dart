import 'package:flutter/material.dart';
import 'package:manager/models/worker.dart';

class GenericForm<T> extends StatefulWidget {
  final T model;
  final Function(T) onSubmit;
  final Map<String, TextEditingController> controllers;
  final Widget? dateField;
  final Widget? workerField;
  final Widget? colorField;

  const GenericForm({
    Key? key,
    required this.model,
    required this.onSubmit,
    required this.controllers,
    this.dateField,
    this.workerField,
    this.colorField,
  }) : super(key: key);

  @override
  _GenericFormState<T> createState() => _GenericFormState<T>();
}

class _GenericFormState<T> extends State<GenericForm<T>> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Form(
        key: _formKey,
        child: Scaffold(
          body: SingleChildScrollView(
            child: Center(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 20),
                        padding: const EdgeInsets.all(10),
                        width: MediaQuery.of(context).size.width / 2.5,
                        height: MediaQuery.of(context).size.height / 1.5,
                        child: Column(
                          children: [
                            Column(
                              children: widget.controllers.entries.map((entry) {
                                return cell(entry);
                              }).toList(),
                            ),
                            if (T == Worker)
                              Expanded(child: widget.colorField!),
                            if (widget.workerField != null)
                              Expanded(child: widget.workerField!),
                          ],
                        ),
                      ),
                      if (widget.dateField != null) widget.dateField!,
                    ],
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton(
                style: ButtonStyle(
                  minimumSize: MaterialStateProperty.all<Size>(Size(120, 50)),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                ),
                onPressed: () async {
                  bool isValid = true;
                  widget.controllers.forEach((key, controller) {
                    if (controller.text.isEmpty) {
                      isValid = false;
                    }
                  });
                  if (isValid && _formKey.currentState!.validate()) {
                    widget.onSubmit(widget.model);
                    Navigator.pop(context, true);
                  }
                },
                child: const Text(
                  'Guardar',
                  style: TextStyle(fontSize: 20),
                ),
              ),
            ],
          ),
        ));
  }
}

Container cell(entry) {
  return Container(
    margin: EdgeInsets.symmetric(vertical: 10),
    child: TextFormField(
      controller: entry.value,
      decoration: InputDecoration(
        labelText: entry.key,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter some text';
        }
        return null;
      },
    ),
  );
}
