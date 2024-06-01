import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/worker.dart';
import '../widgets/weekly_calendar.dart';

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
        toolbarHeight: MediaQuery.of(context).size.height * 0.075,
        backgroundColor: Theme.of(context).colorScheme.background,
        title: Center(
          child: Text(widget.worker.name, style: Theme.of(context).textTheme.displayMedium),
        ),
      ),
      body: Calendar(worker: widget.worker),
    );
  }
}
