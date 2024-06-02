import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/views/workers.dart';

import '../views/worker.dart';
import '../models/worker.dart';
import '../services/worker_handler.dart';

class WorkerScreen extends ConsumerStatefulWidget {
  const WorkerScreen({Key? key}) : super(key: key);

  @override
  _WorkerScreenState createState() => _WorkerScreenState();
}

class _WorkerScreenState extends ConsumerState<WorkerScreen> {
  late Worker selectedWorker;
  final workerHandler = WorkerHandler.instance;
  bool workerSelected = false;

  @override
  void initState() {
    super.initState();
    workerHandler.initWorkers();
  }

  void switchWorker(Worker worker) {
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
    final workersProvider = ref.watch(workerHandlerProvider);
    return workersProvider.workers.isEmpty
        ? Scaffold(
            appBar: AppBar(
              title: const Center(child: Text('Trabajadores')),
            ),
            body: const Center(
              child: Text('No workers found'),
            ),
          )
        : workerSelected
            ? WorkerView(worker: selectedWorker, switchBack: switchBack)
            : Scaffold(
                appBar: AppBar(
                  title: const Center(
                    child: Text('Trabajadores'),
                  ),
                ),
                body: Material(
                  child: WorkersView(
                    workers: workerHandler.workers,
                    switchWorker: switchWorker,
                  ),
                ),
              );
  }
}