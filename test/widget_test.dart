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
    testWidgets(
        'renders collapsible month occupancy calendar, lean Quick-Pad, and indexed footer',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_buildTestApp(surfaceSize: const Size(390, 844)));
      await tester.pumpAndSettle();

      // Occupancy calendar strip + thumb-zone deck + indexed footer
      expect(find.byKey(const Key('kinetic_occupancy_calendar')), findsOneWidget);
      expect(find.byKey(const Key('kinetic_phone_bottombar')), findsOneWidget);
      expect(find.text('+ CITA RÁPIDA'), findsOneWidget);

      // Expand to full Month view and collapse back
      await tester.tap(find.byKey(const Key('toggle_month_calendar_btn')));
      await tester.pumpAndSettle();
      expect(find.text('2 SEMANAS'), findsOneWidget);
      await tester.tap(find.byKey(const Key('toggle_month_calendar_btn')));
      await tester.pumpAndSettle();

      // Open lean Quick-Pad (What & Who only — zero duplicate date/hour grid)
      await tester.tap(find.text('+ CITA RÁPIDA'));
      await tester.pumpAndSettle();
      expect(find.text('RESERVA · QUÉ Y QUIÉN'), findsOneWidget);
      expect(find.text('01 · TRATAMIENTOS'), findsOneWidget);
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
    testWidgets(
        'landscape tablet links Calendar (WHEN) and lean Quick-Pad (WHAT & WHO) with live duration filtering',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester
          .pumpWidget(_buildTestApp(surfaceSize: const Size(1280, 800)));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('kinetic_tablet_topbar')), findsOneWidget);
      expect(find.byKey(const Key('kinetic_occupancy_calendar')), findsOneWidget);
      expect(find.text('RESERVA · QUÉ Y QUIÉN'), findsOneWidget);
      expect(find.text('01 · TRATAMIENTOS'), findsOneWidget);

      // Picking Balayage (150m) in Quick-Pad immediately updates calendar fit indicator
      await tester.tap(find.byKey(const Key('pad_svc_s-balayage')));
      await tester.pumpAndSettle();
      expect(find.textContaining('CABE 3H'), findsWidgets);

      // Expand 2-week occupancy calendar to full Month grid
      await tester.tap(find.byKey(const Key('toggle_month_calendar_btn')));
      await tester.pumpAndSettle();
      expect(find.text('2 SEMANAS'), findsOneWidget);
      await tester.tap(find.byKey(const Key('toggle_month_calendar_btn')));
      await tester.pumpAndSettle();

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
    });

    testWidgets(
        'portrait tablet (768x1024) renders cleanly with occupancy calendar, stock stepper, and dark mode',
        (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester
          .pumpWidget(_buildTestApp(surfaceSize: const Size(768, 1024)));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('kinetic_tablet_topbar')), findsOneWidget);
      expect(find.byKey(const Key('kinetic_occupancy_calendar')), findsOneWidget);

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
