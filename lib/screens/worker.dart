import 'package:flutter/material.dart';

import '../views/create_event.dart';
import '../views/worker_calendar.dart';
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
            return const Center(child: Text('No workers found'));
          }
          return Scaffold(
            appBar: AppBar(
              toolbarHeight: 0,
            ),
            drawer: Drawer(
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
            body: WorkerView(worker: selectedWorker),
          );
        }
      },
    );
  }
}