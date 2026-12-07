import '../models/appointment.dart';
import '../models/client.dart';
import '../models/product.dart';
import '../models/salon_service.dart';
import '../models/worker.dart';
import '../seed/demo_salon_data.dart';

abstract class SalonRepository {
  Future<void> init();

  Future<List<Worker>> getWorkers();
  Future<void> upsertWorker(Worker worker);
  Future<void> deleteWorker(String id);

  Future<List<Client>> getClients();
  Future<void> upsertClient(Client client);
  Future<void> deleteClient(String id);

  Future<List<SalonService>> getServices();
  Future<void> upsertService(SalonService service);
  Future<void> deleteService(String id);

  Future<List<Product>> getProducts();
  Future<void> upsertProduct(Product product);
  Future<void> deleteProduct(String id);

  Future<List<Appointment>> getAppointments();
  Future<void> upsertAppointment(Appointment appointment);
  Future<void> deleteAppointment(String id);

  Future<void> clearAll();
  Future<void> seedDemoData({DateTime? referenceDate});
}

class InMemorySalonRepository implements SalonRepository {
  InMemorySalonRepository({bool seedOnInit = true, DateTime? referenceDate})
      : _seedOnInit = seedOnInit,
        _referenceDate = referenceDate;

  final bool _seedOnInit;
  final DateTime? _referenceDate;
  bool _initialized = false;

  final Map<String, Worker> _workers = {};
  final Map<String, Client> _clients = {};
  final Map<String, SalonService> _services = {};
  final Map<String, Product> _products = {};
  final Map<String, Appointment> _appointments = {};

  @override
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    if (_seedOnInit) {
      await seedDemoData(referenceDate: _referenceDate);
    }
  }

  @override
  Future<List<Worker>> getWorkers() async =>
      _workers.values.toList()..sort((a, b) => a.name.compareTo(b.name));

  @override
  Future<void> upsertWorker(Worker worker) async => _workers[worker.id] = worker;

  @override
  Future<void> deleteWorker(String id) async => _workers.remove(id);

  @override
  Future<List<Client>> getClients() async => _clients.values.toList()
    ..sort((a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()));

  @override
  Future<void> upsertClient(Client client) async => _clients[client.id] = client;

  @override
  Future<void> deleteClient(String id) async => _clients.remove(id);

  @override
  Future<List<SalonService>> getServices() async =>
      _services.values.toList()..sort((a, b) => a.name.compareTo(b.name));

  @override
  Future<void> upsertService(SalonService service) async =>
      _services[service.id] = service;

  @override
  Future<void> deleteService(String id) async => _services.remove(id);

  @override
  Future<List<Product>> getProducts() async =>
      _products.values.toList()..sort((a, b) => a.name.compareTo(b.name));

  @override
  Future<void> upsertProduct(Product product) async =>
      _products[product.id] = product;

  @override
  Future<void> deleteProduct(String id) async => _products.remove(id);

  @override
  Future<List<Appointment>> getAppointments() async =>
      _appointments.values.toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));

  @override
  Future<void> upsertAppointment(Appointment appointment) async =>
      _appointments[appointment.id] = appointment;

  @override
  Future<void> deleteAppointment(String id) async => _appointments.remove(id);

  @override
  Future<void> clearAll() async {
    _workers.clear();
    _clients.clear();
    _services.clear();
    _products.clear();
    _appointments.clear();
  }

  @override
  Future<void> seedDemoData({DateTime? referenceDate}) async {
    await clearAll();
    final bundle = DemoSalonData.create(referenceDate: referenceDate);
    for (final w in bundle.workers) {
      _workers[w.id] = w;
    }
    for (final c in bundle.clients) {
      _clients[c.id] = c;
    }
    for (final s in bundle.services) {
      _services[s.id] = s;
    }
    for (final p in bundle.products) {
      _products[p.id] = p;
    }
    for (final a in bundle.appointments) {
      _appointments[a.id] = a;
    }
  }
}
