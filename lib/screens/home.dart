import 'package:flutter/material.dart';
import 'package:manager/screens/worker.dart';

import 'create_worker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0; // Variable to keep track of the current tab index

  final _tabs = [
    Container(child: Text('Home Tab Content')), // Content for first tab
    WorkerScreen(), // Content for second tab
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /*appBar: AppBar(
        title: const Center(child: Text('Manager')),
      ),*/
      body: _tabs[_currentIndex], // Display the correct tab content
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex, // Set the current tab index
        onTap: (index) {
          setState(() {
            _currentIndex = index; // Update the current tab index
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.work),
            label: 'Worker',
          ),
        ],
      ),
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
