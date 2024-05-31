import 'package:flutter/material.dart';
import 'package:manager/screens/worker.dart';

import 'create_worker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
      ),
      body: WorkerScreen(),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateWorkerScreen()),
          );
          if (result == true) {
            setState(() {}); // Refresh the HomeScreen if a new worker was created
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}