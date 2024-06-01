import 'package:flutter/material.dart';

class GenericForm<T> extends StatefulWidget {
  final T model;
  final Function(T) onSubmit;
  final Map<String, TextEditingController> controllers;
  final Widget? dateField;

  const GenericForm({
    Key? key,
    required this.model,
    required this.onSubmit,
    required this.controllers,
    this.dateField,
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
      child: Center(
        child: SizedBox(
          width: MediaQuery.of(context).size.width / 1.5,
          child: Column(
            children: [
              Column(
                children: widget.controllers.entries.map((entry) {
                  return TextFormField(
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
                  );
                }).toList(),
              ),
              if (widget.dateField != null) widget.dateField!,
              TextButton(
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
                child: const Text('Submit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}