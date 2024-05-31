class EventHandler {
  // singleton
  static final EventHandler _instance = EventHandler._internal();
  factory EventHandler() => _instance;
  EventHandler._internal();

  Future<List> retrieveAllEvents() async {
    return [];
  }
}