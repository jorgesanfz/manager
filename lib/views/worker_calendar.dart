import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/worker.dart';
import '../widgets/weekly_calendar.dart';
import 'create_event.dart';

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
        title: Stack(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(widget.worker.name,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: Theme.of(context).colorScheme.tertiary),),
                const SizedBox(width: 20),
                Icon(Icons.person_search, color: Theme.of(context).colorScheme.secondary, size: 42),
              ],
            ),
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
          ],
        ),
      ),
      body: Calendar(worker: widget.worker),
    );
  }
}
