import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/worker.dart';
import '../widgets/calendar.dart';

class WorkerView extends StatefulWidget {
  WorkerView({Key? key, required this.worker}) : super(key: key);

  final Worker worker;

  @override
  WorkerViewState createState() => WorkerViewState();
}

class WorkerViewState extends State<WorkerView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: Text(widget.worker.name),
        ),
      ),
      body: Calendar(worker: widget.worker),
    );
  }
}
