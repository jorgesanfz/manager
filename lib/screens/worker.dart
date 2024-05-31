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
            body: Stack(
              children: <Widget>[
                WorkerView(worker: selectedWorker),
                Positioned(
                  top: 2, // Adjust this to move the widget vertically
                  left: 60, // Adjust this to move the widget horizontally
                  child: Builder(
                    // Add this
                    builder: (context) => TextButton(
                      onPressed: () {
                        Scaffold.of(context).openDrawer();
                      },
                      child: const Icon(Icons.person_search, size: 36),
                    ),
                  ),
                ),
                Positioned(
                  top: 2, // Adjust this to move the widget vertically
                  right: 60, // Adjust this to move the widget horizontally
                  child: Builder(
                    builder: (context) => TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                CreateEventScreen(workerId: selectedWorker.id),
                          ),
                        );
                      },
                      child: const Icon(Icons.add, size: 36),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }
}
