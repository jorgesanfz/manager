import '../models/worker.dart';

class WorkerHandler {
  List<Worker> retrieveWorkers(){
    return [Worker(name: 'Eva'), Worker(name: 'Jorge')];
  }
}