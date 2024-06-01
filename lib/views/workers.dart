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
          title: 'Trabajadores',
          switchBack: () => Navigator.pop(context),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Container(
        margin: EdgeInsets.all(50),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, // Number of cells in each row
            childAspectRatio: 1.5,
            crossAxisSpacing: 50,
          ),
          itemCount: workers.length,
          itemBuilder: (context, index) {
            final worker = workers[index];
            return GestureDetector(
              onTap: () => switchWorker(workers[index]),
              child: Card(
                child: Center(
                  child: Text(
                    worker.name,
                    style: TextStyle(fontSize: 36),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
