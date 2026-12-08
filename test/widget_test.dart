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
        startTime: DateTime(2026, 12, 8, 10, 0),
        durationMinutes: 60,
        status: AppointmentStatus.confirmed,
      );
      final overlapping = Appointment(
        id: '2',
        clientId: 'c2',
        workerId: 'w1',
        startTime: DateTime(2026, 12, 8, 10, 30),
        durationMinutes: 45,
        status: AppointmentStatus.scheduled,
      );
      final nonOverlapping = Appointment(
        id: '3',
        clientId: 'c2',
        workerId: 'w1',
        startTime: DateTime(2026, 12, 8, 11, 0),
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

  group('KINETIC MONO Phone Layout (iPhone / Android Phone)', () {
    testWidgets('renders indexed footer, thumb-zone deck, and switches tabs cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_buildTestApp(surfaceSize: const Size(390, 844)));
      await tester.pumpAndSettle();

      // Indexed mono bottom bar + thumb-zone action deck visible
      expect(find.byKey(const Key('kinetic_phone_bottombar')), findsOneWidget);
      expect(find.byKey(const Key('kinetic_tablet_topbar')), findsNothing);
      expect(find.text('+ CITA RÁPIDA'), findsOneWidget);
      expect(find.textContaining('CAJA'), findsOneWidget);

      // Open Quick-Pad modal from thumb-zone key & verify Date/Hour + Treatments equal prominence
      await tester.tap(find.text('+ CITA RÁPIDA'));
      await tester.pumpAndSettle();
      expect(find.text('QUICK-PAD · RESERVA'), findsOneWidget);
      expect(find.text('01 · FECHA Y HORA'), findsOneWidget);
      expect(find.text('02 · TRATAMIENTOS'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // Navigate across indexed phone tabs
      await tester.tap(find.text('02 CLI'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Elena Martínez'), findsOneWidget);

      await tester.tap(find.text('03 EQP'));
      await tester.pumpAndSettle();
      expect(find.text('Clara Navarro'), findsOneWidget);

      await tester.tap(find.text('04 CAT'));
      await tester.pumpAndSettle();
      expect(find.text('Balayage & Matiz'), findsOneWidget);

      // Settings -> switch to English reactively
      await tester.tap(find.text('05 CFG'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('01 NOW'), findsOneWidget);
      expect(find.text('03 TEAM'), findsOneWidget);
    });
  });

  group('KINETIC MONO Tablet Layout (iPad / Android Tablet)', () {
    testWidgets('landscape tablet shows Swiss telemetry bar, Schedule Matrix, and Quick-Pad',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester
          .pumpWidget(_buildTestApp(surfaceSize: const Size(1280, 800)));
      await tester.pumpAndSettle();

      // Top Swiss telemetry bar + always-on Date-centered Quick-Pad visible
      expect(find.byKey(const Key('kinetic_tablet_topbar')), findsOneWidget);
      expect(find.byKey(const Key('kinetic_phone_bottombar')), findsNothing);
      expect(find.text('QUICK-PAD · RESERVA'), findsOneWidget);
      expect(find.text('01 · FECHA Y HORA'), findsOneWidget);
      expect(find.text('02 · TRATAMIENTOS'), findsOneWidget);
      expect(find.byKey(const Key('quick_pad_reserve_btn')), findsOneWidget);

      // 1-tap hour selection in Quick-Pad updates the reservation trigger
      await tester.tap(find.text('15:30').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('15:30'), findsWidgets);

      // Switch Schedule Canvas to Multi-Stylist Grid and Week View
      await tester.tap(find.text('COLUMNAS'));
      await tester.pumpAndSettle();
      expect(find.text('Clara Navarro'), findsOneWidget);

      await tester.tap(find.text('SEMANA'));
      await tester.pumpAndSettle();
      expect(find.text('Lun'), findsOneWidget);

      // Navigate via Swiss indexed top tabs
      await tester.tap(find.text('02 CLIENTES'));
      await tester.pumpAndSettle();
      expect(find.text('Historial de citas'), findsOneWidget);

      await tester.tap(find.text('03 EQUIPO'));
      await tester.pumpAndSettle();
      expect(find.text('Agenda del estilista'), findsOneWidget);
    });

    testWidgets('portrait tablet (768x1024) renders cleanly with stock stepper and dark mode',
        (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester
          .pumpWidget(_buildTestApp(surfaceSize: const Size(768, 1024)));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('kinetic_tablet_topbar')), findsOneWidget);

      // Compact indexed tab 04 CAT
      await tester.tap(find.text('04 CAT'));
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

      // Toggle dark mode from Swiss top bar
      await tester.tap(find.byIcon(Icons.dark_mode_outlined));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    });
  });
}
