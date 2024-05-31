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
  final workerHandler = WorkerHandler();
  late List<Worker> workers;

  @override
  void initState() {
    super.initState();
    workers = workerHandler.retrieveWorkers();
    selectedWorker = workers.first;
  }

  void switchWorker(Worker worker) {
    print('Switching to worker: ${worker.name}');
    setState(() {
      selectedWorker = worker;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Center(
          child: Text(selectedWorker.name),
        ),
      ),
      body: Row(
        children: [
          Drawer(
            width: MediaQuery.of(context).size.width / 10,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.zero),
            ),
            child: ListView(
              children: workerHandler.retrieveWorkers().map((worker) {
                return ListTile(
                  title: Text(worker.name),
                  onTap: () => switchWorker(worker),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: WorkerView(worker: selectedWorker),
          ),
        ],
      ),
    );
  }
}
