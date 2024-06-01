import 'package:flutter/material.dart';

import '../models/worker.dart';
import '../widgets/center_row_appbar.dart';

class WorkersView extends StatelessWidget {
  final List<Worker> workers;
  final void Function(Worker worker) switchWorker;

  const WorkersView(
      {Key? key, required this.workers, required this.switchWorker})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: CenterTitleRow(
          title: 'Workers',
          switchBack: () => Navigator.pop(context),
        ),
        automaticallyImplyLeading: false,
      ),
      body: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
        ),
        itemCount: workers.length,
        itemBuilder: (context, index) {
          final worker = workers[index];
          return Card(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                TextButton(
                    child: Text(worker.name),
                    onPressed: () => switchWorker(workers[index])),
                // Add more details about the worker here
              ],
            ),
          );
        },
      ),
    );
  }
}
