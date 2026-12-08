import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/appointment.dart';
import '../data/models/client.dart';
import '../data/models/product.dart';
import '../data/models/salon_service.dart';
import '../data/models/salon_settings.dart';
import '../data/models/worker.dart';
import '../data/repositories/salon_repository.dart';
import '../data/repositories/sqlite_salon_repository.dart';

enum AgendaViewMode { matrix, grid, week }

enum PhoneAgendaStyle { timeline, list }

class FreeGap {
  const FreeGap({
    required this.startTime,
    required this.durationMinutes,
    this.workerId,
  });

  final DateTime startTime;
  final int durationMinutes;
  final String? workerId;
}

class QuickPadDraft {
  const QuickPadDraft({
    required this.slotTime,
    this.workerId,
  });

  final DateTime slotTime;
  final String? workerId;
}

final salonRepositoryProvider = Provider<SalonRepository>((ref) {
  if (kIsWeb) {
    return InMemorySalonRepository();
  }
  return SqliteSalonRepository();
});

class SettingsNotifier extends StateNotifier<SalonSettings> {
  SettingsNotifier() : super(const SalonSettings()) {
    _load();
  }

  static const _kSalonName = 'salon_name';
  static const _kLang = 'language_code';
  static const _kTheme = 'theme_mode';
  static const _kOpenHour = 'open_hour';
  static const _kCloseHour = 'close_hour';
  static const _kCurrency = 'currency_symbol';

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeName = prefs.getString(_kTheme);
      final themeMode = switch (themeName) {
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => ThemeMode.light,
      };
      state = SalonSettings(
        salonName: prefs.getString(_kSalonName) ?? state.salonName,
        languageCode: prefs.getString(_kLang) ?? state.languageCode,
        themeMode: themeMode,
        openHour: prefs.getInt(_kOpenHour) ?? state.openHour,
        closeHour: prefs.getInt(_kCloseHour) ?? state.closeHour,
        currencySymbol: prefs.getString(_kCurrency) ?? state.currencySymbol,
      );
    } catch (_) {
      // Fallback to defaults if SharedPreferences isn't available in tests
    }
  }

  Future<void> update(SalonSettings next) async {
    state = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kSalonName, next.salonName);
      await prefs.setString(_kLang, next.languageCode);
      await prefs.setString(_kTheme, next.themeMode.name);
      await prefs.setInt(_kOpenHour, next.openHour);
      await prefs.setInt(_kCloseHour, next.closeHour);
      await prefs.setString(_kCurrency, next.currencySymbol);
    } catch (_) {}
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SalonSettings>(
  (ref) => SettingsNotifier(),
);

class SalonDataState {
  const SalonDataState({
    this.workers = const [],
    this.clients = const [],
    this.services = const [],
    this.products = const [],
    this.appointments = const [],
    this.isLoading = true,
  });

  final List<Worker> workers;
  final List<Client> clients;
  final List<SalonService> services;
  final List<Product> products;
  final List<Appointment> appointments;
  final bool isLoading;

  SalonDataState copyWith({
    List<Worker>? workers,
    List<Client>? clients,
    List<SalonService>? services,
    List<Product>? products,
    List<Appointment>? appointments,
    bool? isLoading,
  }) {
    return SalonDataState(
      workers: workers ?? this.workers,
      clients: clients ?? this.clients,
      services: services ?? this.services,
      products: products ?? this.products,
      appointments: appointments ?? this.appointments,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  Worker? workerById(String id) {
    for (final w in workers) {
      if (w.id == id) return w;
    }
    return null;
  }

  Client? clientById(String id) {
    for (final c in clients) {
      if (c.id == id) return c;
    }
    return null;
  }

  SalonService? serviceById(String id) {
    for (final s in services) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<SalonService> servicesForAppointment(Appointment appointment) {
    return appointment.serviceIds
        .map(serviceById)
        .whereType<SalonService>()
        .toList();
  }

  List<Appointment> appointmentsForDay(DateTime day) {
    return appointments
        .where((a) =>
            a.startTime.year == day.year &&
            a.startTime.month == day.month &&
            a.startTime.day == day.day)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  List<Appointment> appointmentsForClient(String clientId) {
    return appointments.where((a) => a.clientId == clientId).toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
  }

  List<Appointment> appointmentsForWorker(String workerId) {
    return appointments.where((a) => a.workerId == workerId).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  Appointment? findConflict(Appointment candidate) {
    if (!candidate.status.isActive) return null;
    for (final existing in appointments) {
      if (existing.id == candidate.id) continue;
      if (existing.workerId != candidate.workerId) continue;
      if (candidate.overlapsWith(existing)) return existing;
    }
    return null;
  }

  /// Finds open gaps >= 30m for a given day (optionally filtered to one stylist).
  List<FreeGap> findFreeGaps({
    required DateTime day,
    required int openHour,
    required int closeHour,
    String? workerId,
  }) {
    final targetWorkers = workerId != null
        ? workers.where((w) => w.id == workerId).toList()
        : workers.where((w) => w.active).toList();
    if (targetWorkers.isEmpty) return const [];

    final dayStart = DateTime(day.year, day.month, day.day, openHour);
    final dayEnd = DateTime(day.year, day.month, day.day, closeHour);
    final gaps = <FreeGap>[];

    for (final w in targetWorkers) {
      final wAppts = appointmentsForDay(day)
          .where((a) => a.workerId == w.id && a.status.isActive)
          .toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));

      DateTime cursor = dayStart;
      for (final a in wAppts) {
        if (a.startTime.isAfter(cursor)) {
          final diff = a.startTime.difference(cursor).inMinutes;
          if (diff >= 30) {
            gaps.add(FreeGap(
              startTime: cursor,
              durationMinutes: diff,
              workerId: w.id,
            ));
          }
        }
        if (a.endTime.isAfter(cursor)) {
          cursor = a.endTime;
        }
      }
      if (dayEnd.isAfter(cursor)) {
        final tail = dayEnd.difference(cursor).inMinutes;
        if (tail >= 30) {
          gaps.add(FreeGap(
            startTime: cursor,
            durationMinutes: tail,
            workerId: w.id,
          ));
        }
      }
    }

    gaps.sort((a, b) => a.startTime.compareTo(b.startTime));
    return gaps;
  }
}

class SalonController extends StateNotifier<SalonDataState> {
  SalonController(this._repo) : super(const SalonDataState()) {
    loadAll();
  }

  final SalonRepository _repo;

  Future<void> loadAll() async {
    await _repo.init();
    final results = await Future.wait([
      _repo.getWorkers(),
      _repo.getClients(),
      _repo.getServices(),
      _repo.getProducts(),
      _repo.getAppointments(),
    ]);
    if (!mounted) return;
    state = SalonDataState(
      workers: results[0] as List<Worker>,
      clients: results[1] as List<Client>,
      services: results[2] as List<SalonService>,
      products: results[3] as List<Product>,
      appointments: results[4] as List<Appointment>,
      isLoading: false,
    );
  }

  Future<void> saveWorker(Worker worker) async {
    await _repo.upsertWorker(worker);
    final workers = await _repo.getWorkers();
    if (!mounted) return;
    state = state.copyWith(workers: workers);
  }

  Future<void> deleteWorker(String id) async {
    await _repo.deleteWorker(id);
    final workers = await _repo.getWorkers();
    if (!mounted) return;
    state = state.copyWith(workers: workers);
  }

  Future<void> saveClient(Client client) async {
    await _repo.upsertClient(client);
    final clients = await _repo.getClients();
    if (!mounted) return;
    state = state.copyWith(clients: clients);
  }

  Future<void> deleteClient(String id) async {
    await _repo.deleteClient(id);
    final clients = await _repo.getClients();
    if (!mounted) return;
    state = state.copyWith(clients: clients);
  }

  Future<void> saveService(SalonService service) async {
    await _repo.upsertService(service);
    final services = await _repo.getServices();
    if (!mounted) return;
    state = state.copyWith(services: services);
  }

  Future<void> deleteService(String id) async {
    await _repo.deleteService(id);
    final services = await _repo.getServices();
    if (!mounted) return;
    state = state.copyWith(services: services);
  }

  Future<void> saveProduct(Product product) async {
    await _repo.upsertProduct(product);
    final products = await _repo.getProducts();
    if (!mounted) return;
    state = state.copyWith(products: products);
  }

  Future<void> adjustProductStock(Product product, int delta) async {
    final nextStock = (product.stock + delta).clamp(0, 9999);
    await saveProduct(product.copyWith(stock: nextStock));
  }

  Future<void> deleteProduct(String id) async {
    await _repo.deleteProduct(id);
    final products = await _repo.getProducts();
    if (!mounted) return;
    state = state.copyWith(products: products);
  }

  Future<void> saveAppointment(Appointment appointment) async {
    await _repo.upsertAppointment(appointment);
    final appointments = await _repo.getAppointments();
    if (!mounted) return;
    state = state.copyWith(appointments: appointments);
  }

  Future<void> updateAppointmentStatus(
      Appointment appointment, AppointmentStatus status) async {
    await saveAppointment(appointment.copyWith(status: status));
  }

  Future<void> deleteAppointment(String id) async {
    await _repo.deleteAppointment(id);
    final appointments = await _repo.getAppointments();
    if (!mounted) return;
    state = state.copyWith(appointments: appointments);
  }

  Future<void> loadDemoData() async {
    state = state.copyWith(isLoading: true);
    await _repo.seedDemoData();
    await loadAll();
  }

  Future<void> clearAllData() async {
    state = state.copyWith(isLoading: true);
    await _repo.clearAll();
    await loadAll();
  }
}

final salonProvider = StateNotifierProvider<SalonController, SalonDataState>(
  (ref) => SalonController(ref.watch(salonRepositoryProvider)),
);

// UI Navigation & Agenda State Providers
final currentTabProvider = StateProvider<int>((ref) => 0);

final selectedDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

final agendaViewModeProvider =
    StateProvider<AgendaViewMode>((ref) => AgendaViewMode.matrix);

final phoneAgendaStyleProvider =
    StateProvider<PhoneAgendaStyle>((ref) => PhoneAgendaStyle.list);

final selectedWorkerFilterProvider = StateProvider<String?>((ref) => null);

final selectedAppointmentIdProvider = StateProvider<String?>((ref) => null);

final quickPadDraftProvider = StateProvider<QuickPadDraft?>((ref) => null);
