import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/data/models/appointment.dart';
import 'package:manager/data/repositories/salon_repository.dart';
import 'package:manager/main.dart';
import 'package:manager/providers/salon_providers.dart';

Widget _buildTestApp({required Size surfaceSize, SalonRepository? repo}) {
  final testRepo = repo ?? InMemorySalonRepository();
  return ProviderScope(
    overrides: [
      salonRepositoryProvider.overrideWithValue(testRepo),
    ],
    child: MediaQuery(
      data: MediaQueryData(size: surfaceSize),
      child: const SalonManagerApp(),
    ),
  );
}

void main() {
  group('Domain logic', () {
    test('Appointment overlap detection flags conflicts for same stylist', () {
      final a1 = Appointment(
        id: '1',
        clientId: 'c1',
        workerId: 'w1',
        startTime: DateTime(2026, 12, 6, 10, 0),
        durationMinutes: 60,
        status: AppointmentStatus.confirmed,
      );
      final overlapping = Appointment(
        id: '2',
        clientId: 'c2',
        workerId: 'w1',
        startTime: DateTime(2026, 12, 6, 10, 30),
        durationMinutes: 45,
        status: AppointmentStatus.scheduled,
      );
      final nonOverlapping = Appointment(
        id: '3',
        clientId: 'c2',
        workerId: 'w1',
        startTime: DateTime(2026, 12, 6, 11, 0),
        durationMinutes: 30,
        status: AppointmentStatus.scheduled,
      );
      final cancelled = overlapping.copyWith(
        id: '4',
        status: AppointmentStatus.cancelled,
      );

      expect(a1.overlapsWith(overlapping), isTrue);
      expect(a1.overlapsWith(nonOverlapping), isFalse);
      expect(a1.overlapsWith(cancelled), isFalse);
    });
  });

  group('Adaptive Phone Layout (iPhone / Android Phone)', () {
    testWidgets('uses NavigationBar and navigates across all 5 tabs cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_buildTestApp(surfaceSize: const Size(390, 844)));
      await tester.pumpAndSettle();

      // Phone shell uses bottom NavigationBar (not NavigationRail)
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      // Navigate to Clients
      await tester.tap(find.text('Clientes'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Elena Martínez'), findsOneWidget);

      // Navigate to Stylists (Equipo)
      await tester.tap(find.text('Equipo'));
      await tester.pumpAndSettle();
      expect(find.text('Clara Navarro'), findsOneWidget);

      // Navigate to Catalog (Services -> Products)
      await tester.tap(find.text('Catálogo'));
      await tester.pumpAndSettle();
      expect(find.text('Balayage & Matiz'), findsOneWidget);

      await tester.tap(find.textContaining('Productos'));
      await tester.pumpAndSettle();
      expect(find.text('Champú Botánico Salvia 250ml'), findsOneWidget);

      // Navigate to Settings & switch language to English
      await tester.tap(find.text('Ajustes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      // Verify entire UI reactively translated
      expect(find.text('Schedule'), findsOneWidget);
      expect(find.text('Stylists'), findsOneWidget);
      expect(find.text('Settings'), findsWidgets);
    });
  });

  group('Adaptive Tablet Layout (iPad / Android Tablet)', () {
    testWidgets('uses NavigationRail, multi-stylist columns, and master-detail',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester
          .pumpWidget(_buildTestApp(surfaceSize: const Size(1280, 800)));
      await tester.pumpAndSettle();

      // Tablet shell uses NavigationRail (not NavigationBar)
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      // Multi-stylist reception columns visible on Agenda
      expect(find.text('Clara Navarro'), findsOneWidget);
      expect(find.text('Mateo Soler'), findsOneWidget);
      expect(find.text('Resumen del día'), findsOneWidget);

      // Switch to Week View on tablet
      await tester.tap(find.text('Semana'));
      await tester.pumpAndSettle();
      expect(find.text('Lun'), findsOneWidget);
      expect(find.text('Dom'), findsOneWidget);

      // Clients master-detail split view shows selected client hair notes
      await tester.tap(find.text('Clientes'));
      await tester.pumpAndSettle();
      expect(find.text('Historial de citas'), findsOneWidget);

      // Stylists master-detail split view
      await tester.tap(find.text('Equipo'));
      await tester.pumpAndSettle();
      expect(find.text('Agenda del estilista'), findsOneWidget);
    });

    testWidgets('portrait tablet (768x1024) renders compact rail and catalog stock stepper',
        (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester
          .pumpWidget(_buildTestApp(surfaceSize: const Size(768, 1024)));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      // Go to Catalog -> Products and increment stock
      await tester.tap(find.text('Catálogo'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Productos'));
      await tester.pumpAndSettle();

      expect(find.text('Stock: 12'), findsOneWidget);
      final shampooCard = find.ancestor(
        of: find.text('Champú Botánico Salvia 250ml'),
        matching: find.byType(Card),
      );
      await tester.tap(
        find.descendant(of: shampooCard, matching: find.byIcon(Icons.add)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Stock: 13'), findsOneWidget);

      // Switch to dark theme via rail trailing button
      await tester.tap(find.byIcon(Icons.dark_mode_outlined));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    });
  });
}
