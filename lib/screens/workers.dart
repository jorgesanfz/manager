import 'package:flutter/material.dart';
import 'package:manager/views/workers.dart';

import '../views/worker.dart';
import '../models/worker.dart';
import '../services/worker_handler.dart';
import '../widgets/center_row_appbar.dart';

class WorkerScreen extends StatefulWidget {
  const WorkerScreen({Key? key}) : super(key: key);

  @override
  State<WorkerScreen> createState() => WorkerScreenState();
}

class WorkerScreenState extends State<WorkerScreen> {
  late Worker selectedWorker;
  final workerHandler = WorkerHandler.instance;
  late Future<List<Worker>> workersFuture;
  bool workerSelected = false;

  @override
  void initState() {
    super.initState();
    workersFuture = initScreen();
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
      workerSelected = true;
    });
  }

  void switchBack() {
    setState(() {
      workerSelected = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Worker>>(
      future: workersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        } else if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        } else if (snapshot.data == null) {
          return const CircularProgressIndicator();
        } else {
          final workers = snapshot.data!;
          if (workers.isEmpty) {
            return Scaffold(
              appBar: AppBar(
                title: const Center(child: Text('Trabajadores')),
              ),
              body: const Center(
                child: Text('No workers found'),
              ),
            );
          }
          return workerSelected
              ? WorkerView(worker: selectedWorker, switchBack: switchBack)
              : Scaffold(
                  appBar: AppBar(
                    title: const Center(
                      child: Text('Trabajadores'),
                    ),
                  ),
                  body: Material(
                    child: WorkersView(
                      workers: workers,
                      switchWorker: switchWorker,
                    ),
                  ),
                );
        }
      },
    );
  }
}
