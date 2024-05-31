import 'package:flutter/material.dart';
import 'package:manager/views/worker.dart';

import '../models/worker.dart';
import '../services/worker_handler.dart';

class WorkerScreen extends StatefulWidget {
  const WorkerScreen({Key? key}) : super(key: key);

  @override
  State<WorkerScreen> createState() => WorkerScreenState();
}

class WorkerScreenState extends State<WorkerScreen> {
  late Worker selectedWorker;
  final workerHandler = WorkerHandler.instance;
  late Future<List<Worker>> workersFuture;

  @override
  void initState() {
    super.initState();
    workersFuture = initScreen(); // Initialize workersFuture here
  }

  Future<List<Worker>> initScreen() async {
    final workers = await workerHandler.retrieveWorkers();
    if (workers.isNotEmpty) {
      setState(() {
        selectedWorker = workers.first;
      });
    }
    return workers;
  }

  void switchWorker(Worker worker) {
    print('Switching to worker: ${worker.name}');
    setState(() {
      selectedWorker = worker;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Worker>>(
      future: workersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return CircularProgressIndicator(); // Show a loading spinner while waiting for the workers to load
        } else if (snapshot.hasError) {
          return Text(
              'Error: ${snapshot.error}'); // Show an error message if something went wrong
        } else if (snapshot.data == null) {
          return CircularProgressIndicator(); // Show a loading spinner if data is not yet available
        } else {
          final workers = snapshot.data!;
          if (workers.isEmpty) {
            return Text(
                'No workers found'); // Show a message if the workers list is empty
          }
          return Scaffold(
            /*appBar: AppBar(
              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
              title: Center(
                child: Text(selectedWorker.name),
              ),
            ),*/
            body: Row(
              children: [
                Drawer(
                  width: MediaQuery.of(context).size.width / 10,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.zero),
                  ),
                  child: ListView(
                    children: workers.map((worker) {
                      return ListTile(
                        title: Text(worker.name),
                        onTap: () => switchWorker(worker),
                      );
                    }).toList(),
                  ),
                ),
                Expanded(
                      child: WorkerView(worker: selectedWorker)
                ), // Add the WorkerView widget here
              ],
            ),
          );
        }
      },
    );
  }
}
