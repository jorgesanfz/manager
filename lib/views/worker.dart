import 'package:flutter/cupertino.dart';

import '../models/worker.dart';
import '../widgets/board.dart';
import '../widgets/calendar.dart';

class WorkerView extends StatefulWidget {
  WorkerView({Key? key, required this.worker}) : super(key: key);

  final Worker worker;

  @override
  WorkerViewState createState() => WorkerViewState();
}

class WorkerViewState extends State<WorkerView> {
  @override
  Widget build(BuildContext context) {
    return Calendar();
  }
}
