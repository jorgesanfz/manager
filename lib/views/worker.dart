import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:manager/widgets/center_row_appbar.dart';

import '../models/worker.dart';
import '../widgets/calendars/weekly_calendar.dart';
import '../widgets/forms/create_event.dart';

class WorkerView extends StatefulWidget {
  WorkerView({Key? key, required this.worker, required this.switchBack})
      : super(key: key);

  final Worker worker;
  final void Function() switchBack;

  @override
  WorkerViewState createState() => WorkerViewState();
}

class WorkerViewState extends State<WorkerView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          toolbarHeight: MediaQuery.of(context).size.height * 0.075,
          title: CenterTitleRow(
            title: widget.worker.name.toLowerCase(),
            switchBack: widget.switchBack,
            style: Theme.of(context)
                .textTheme
                .displayMedium
                ?.copyWith(color: Theme.of(context).colorScheme.primary),
          ),
          automaticallyImplyLeading: false,
        ),
        body: Calendar(worker: widget.worker),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateEventWidget(
                    workerPhone: widget.worker.phone,
                  ),
                ),
              );
            },
            child: const Icon(Icons.add),
          ),
        ));
  }
}

/*

Positioned(
  right: 0,
  child: Builder(
    builder: (context) => TextButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CreateEventScreen(
              workerPhone: widget.worker.phone,
            ),
          ),
        );
      },
      child: const Icon(Icons.add, size: 36),
    ),
  ),
),
 */
