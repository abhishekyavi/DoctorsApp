import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/data/demo_data.dart';
import 'package:hello_world/data/demo_practice_backend.dart';
import 'package:hello_world/main.dart';
import 'package:hello_world/models/appointment.dart';
import 'package:hello_world/models/payment.dart';
import 'package:hello_world/state/practice_store.dart';
import 'package:hello_world/utils/formatters.dart';
import 'package:hello_world/widgets/floating_nav_bar.dart';
import 'package:material_ui/material_ui.dart';

/// Wednesday 16 Dec 2026, 10:40 AM: a working day mid-morning.
final fixedNow = DateTime(2026, 12, 16, 10, 40);
DateTime clock() => fixedNow;

/// A second store on the same clock gives the expected numbers.
PracticeStore expectedStore() => PracticeStore(
      clock: clock,
      backend: DemoPracticeBackend(clock: clock),
    );

void setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> launch(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  ThemeMode theme = ThemeMode.light,
}) async {
  setSize(tester, size);
  await tester.pumpWidget(
    PracticeApp(
      clock: clock,
      themeMode: theme,
      backend: DemoPracticeBackend(clock: clock),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> signIn(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  ThemeMode theme = ThemeMode.light,
}) async {
  await launch(tester, size: size, theme: theme);
  await tester.tap(find.text('Use demo PIN'));
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

Finder navItem(String label) => find.descendant(
      of: find.byType(FloatingNavBar),
      matching: find.text(label),
    );

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(navItem(label));
  await tester.pumpAndSettle();
}

PracticeStore storeOf(WidgetTester tester) =>
    PracticeScope.read(tester.element(find.byType(Scaffold).last));

void main() {
  group('Sign in', () {
    testWidgets('typing any 4-digit PIN signs in after loading', (
      tester,
    ) async {
      await launch(tester);
      expect(find.text(appName), findsWidgets);
      expect(find.text(dentist.name), findsOneWidget);
      expect(find.text('Enter your 4-digit PIN'), findsOneWidget);

      for (final digit in ['1', '9', '7', '3']) {
        await tester.tap(find.text(digit));
        await tester.pump();
      }
      expect(find.text('Signing you in…'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Dr. Ananya'), findsOneWidget);
      expect(find.byType(FloatingNavBar), findsOneWidget);
    });

    testWidgets('"Use demo PIN" signs in', (tester) async {
      await signIn(tester);
      expect(find.text('Good morning,'), findsOneWidget);
      expect(find.text('NEXT PATIENT'), findsOneWidget);
    });
  });

  group('Today dashboard', () {
    testWidgets('summary cards match the fixed-clock data', (tester) async {
      final s = expectedStore();
      expect(s.todaysCount, 9);
      expect(s.newTodayCount, 2);
      expect(s.returningTodayCount, 7);
      expect(s.collectedToday, greaterThan(0));
      expect(s.pendingDues, greaterThan(0));

      await signIn(tester);
      expect(find.text("Today's appointments"), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(find.text('2 new'), findsOneWidget);
      expect(find.text('7 returning'), findsOneWidget);

      await tester.drag(
          find.text("Today's appointments"), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(find.text(formatInr(s.collectedToday)), findsWidgets);
      expect(find.text(formatInr(s.pendingDues)), findsOneWidget);
    });

    testWidgets('next patient card and a time-ordered timeline', (
      tester,
    ) async {
      final s = expectedStore();
      final next = s.nextPatient!;
      expect(next.patient.name, 'Tanvi Chavan');
      expect(s.currentAppointment!.patient.name, 'Priya Sharma');

      await signIn(tester, size: const Size(390, 2600));
      expect(find.text('in 50 min'), findsOneWidget);
      expect(find.text(next.patient.name), findsWidgets);
      expect(find.text('New patient'), findsOneWidget);

      final names = [for (final a in s.todaysAppointments) a.patient.name];
      final times = [for (final a in s.todaysAppointments) a.dateTime];
      expect(times, [...times]..sort());
      double top(String name) => tester.getTopLeft(find.text(name).last).dy;
      for (var i = 1; i < names.length; i++) {
        expect(top(names[i]), greaterThan(top(names[i - 1])));
      }
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.text('In chair'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Now\n10:40 AM'), findsOneWidget);
    });
  });

  group('Schedule', () {
    testWidgets('day view shows slot groups, booked and free slots', (
      tester,
    ) async {
      await signIn(tester);
      await openTab(tester, 'Schedule');
      expect(find.text('Morning'), findsOneWidget);
      expect(find.text('9 booked'), findsOneWidget);
      expect(find.text('Ananya Rao'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Free slot').first, 300);
      expect(find.text('Free slot'), findsWidgets);
    });

    testWidgets('Sundays are closed; week view totals each day', (
      tester,
    ) async {
      final s = expectedStore();
      await signIn(tester);
      await openTab(tester, 'Schedule');
      await tester.tap(find.bySemanticsLabel(RegExp(r'^Sun, 20 Dec 2026')));
      await tester.pumpAndSettle();
      expect(find.text('Clinic closed on Sundays'), findsOneWidget);

      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      final total =
          s.weekOf(s.today).fold(0, (sum, d) => sum + s.bookedCountOn(d));
      expect(find.text('$total appointments this week'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Closed'), 300);
      expect(find.text('Closed'), findsOneWidget);
    });
  });

  group('Patients', () {
    testWidgets('search by name and phone', (tester) async {
      await signIn(tester);
      await openTab(tester, 'Patients');
      await tester.enterText(find.byType(TextField), 'priya');
      await tester.pumpAndSettle();
      expect(find.text('Priya Sharma'), findsOneWidget);
      expect(find.text('1 shown · sorted by next visit'), findsOneWidget);

      final phone = demoPatients[2].phone.replaceAll(RegExp(r'\D'), '');
      await tester.enterText(
        find.byType(TextField),
        phone.substring(phone.length - 5),
      );
      await tester.pumpAndSettle();
      expect(find.text(demoPatients[2].name), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No patients found'), findsOneWidget);
    });

    testWidgets('every filter chip shows the matching patients', (
      tester,
    ) async {
      final s = expectedStore();
      await signIn(tester);
      await openTab(tester, 'Patients');
      for (final filter in PatientFilter.values) {
        final expected = s.filteredPatients(filter: filter);
        expect(expected, isNotEmpty, reason: filter.label);
        final chip = find.byKey(ValueKey('filter-${filter.name}'));
        await tester.ensureVisible(chip);
        await tester.pumpAndSettle();
        await tester.tap(chip);
        await tester.pumpAndSettle();
        expect(
          find.text('${expected.length} shown · sorted by next visit'),
          findsOneWidget,
          reason: filter.label,
        );
        expect(find.text(expected.first.name), findsOneWidget);
      }
      expect(s.filteredPatients(filter: PatientFilter.activeToday).length, 9);
      expect(
        s.filteredPatients(filter: PatientFilter.newPatients).length +
            s.filteredPatients(filter: PatientFilter.returning).length,
        s.patients.length,
      );
    });
  });

  testWidgets('patient profile tabs: visits, services and payments', (
    tester,
  ) async {
    final s = expectedStore();
    final priya = s.patients.first;
    await signIn(tester);
    await openTab(tester, 'Patients');
    await tester.enterText(find.byType(TextField), 'Priya');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Priya Sharma'));
    await tester.pumpAndSettle();

    expect(find.text('Medical alerts'), findsOneWidget);
    expect(find.text('• Allergic to penicillin'), findsOneWidget);
    expect(find.text('Root canal, lower left molar'), findsOneWidget);
    expect(find.text('Sitting ${s.sittingsDone(s.planOf(priya)!)} of 3 done'),
        findsOneWidget);

    await tester.tap(find.widgetWithText(Tab, 'Visits'));
    await tester.pumpAndSettle();
    final visits = s.visitsOf(priya);
    expect(find.text(visits.first.service.name), findsWidgets);
    expect(find.text('First visit'), findsWidgets);

    await tester.tap(find.widgetWithText(Tab, 'Services'));
    await tester.pumpAndSettle();
    for (final h in s.servicesTaken(priya)) {
      expect(find.text(h.service.name), findsWidgets);
      expect(find.text('×${h.count}'), findsWidgets);
    }

    await tester.tap(find.widgetWithText(Tab, 'Payments'));
    await tester.pumpAndSettle();
    expect(find.text('Total paid'), findsOneWidget);
    expect(find.text(formatInr(s.paidBy(priya))), findsOneWidget);
    expect(find.text(formatInr(s.dueOf(priya))), findsOneWidget);
    expect(find.textContaining(s.invoicesOf(priya).first.id), findsOneWidget);
  });

  testWidgets('check in → start → complete updates the dashboard', (
    tester,
  ) async {
    final s = expectedStore();
    final price = s.nextPatient!.service.price;
    await signIn(tester);

    await tester.tap(find.text('NEXT PATIENT'));
    await tester.pumpAndSettle();
    expect(find.text('Appointment'), findsOneWidget);
    expect(find.text('Pain while chewing on the right side'), findsOneWidget);

    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete visit'));
    await tester.pumpAndSettle();

    expect(find.text('Record payment'), findsWidgets);
    expect(find.text('Record ${formatInr(price)}'), findsOneWidget);
    await tester.tap(find.text('Card'));
    await tester.tap(find.text('Record ${formatInr(price)}'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Visit completed'), findsNothing);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('2 done · 7 to go'), findsOneWidget);
    final store = storeOf(tester);
    expect(store.collectedToday, s.collectedToday + price);
    expect(store.recentPayments(1).single.method, PaymentMethod.card);
    expect(store.nextPatient!.patient.name, isNot('Tanvi Chavan'));
  });

  testWidgets('record payment for a due invoice clears the due', (
    tester,
  ) async {
    await signIn(tester);
    final store = storeOf(tester);
    final invoice = store.outstandingInvoices.first;
    final patient = invoice.patient;
    final dueBefore = store.dueOf(patient);
    final pendingBefore = store.pendingDues;
    final balance = store.balanceOf(invoice);

    store.recordPayment(invoice, balance, PaymentMethod.upi);
    expect(store.dueOf(patient), dueBefore - balance);
    expect(store.pendingDues, pendingBefore - balance);
    expect(store.statusOf(invoice), InvoiceStatus.paid);

    // Completing without paying adds the visit's price to the dues.
    final next = store.nextPatient!;
    store
      ..checkIn(next.id)
      ..startVisit(next.id);
    final created = store.complete(next.id);
    expect(store.pendingDues, pendingBefore - balance + created.amount);
    expect(store.statusOf(created), InvoiceStatus.due);
    expect(store.appointmentById(next.id).status, AppointmentStatus.completed);

    await openTab(tester, 'Payments');
    expect(find.text('Outstanding dues'), findsOneWidget);
    expect(find.text(formatInr(store.collectedThisMonth)), findsWidgets);
  });

  testWidgets('More: dark mode toggle and reset demo data', (tester) async {
    await signIn(tester);
    final store = storeOf(tester);
    store.markNoShow(store.nextPatient!.id);
    await openTab(tester, 'More');
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(store.themeMode, ThemeMode.dark);
    await tester.scrollUntilVisible(find.text('Reset demo data'), 200);
    await tester.tap(find.text('Reset demo data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(store.nextPatient!.patient.name, 'Tanvi Chavan');
  });

  test('new vs returning follows completed visits before the appointment', () {
    final s = expectedStore();
    for (final a in s.todaysAppointments) {
      final hadVisit = s.visitsOf(a.patient).any(
            (v) =>
                v.status == AppointmentStatus.completed &&
                v.dateTime.isBefore(a.dateTime),
          );
      expect(s.isNewFor(a), !hadVisit, reason: a.patient.name);
    }
  });

  test('demo data is deterministic for the same clock', () {
    final a = expectedStore();
    final b = expectedStore();
    expect(a.collectedThisMonth, b.collectedThisMonth);
    expect(a.pendingDues, b.pendingDues);
    expect(
      [for (final x in a.appointmentsOn(addDays(a.today, 3))) x.id],
      [for (final x in b.appointmentsOn(addDays(b.today, 3))) x.id],
    );
  });

  group('Layout', () {
    for (final (name, size) in const [
      ('360×800', Size(360, 800)),
      ('390×844', Size(390, 844)),
      ('desktop', Size(1280, 800)),
    ]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('every screen fits at $name (${theme.name})', (
          tester,
        ) async {
          await signIn(tester, size: size, theme: theme);
          expect(tester.takeException(), isNull);
          for (final tab in ['Schedule', 'Patients', 'Payments', 'More']) {
            await openTab(tester, tab);
            expect(tester.takeException(), isNull, reason: tab);
          }
          await openTab(tester, 'Schedule');
          await tester.tap(find.text('Week'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await openTab(tester, 'Patients');
          await tester.enterText(find.byType(TextField), 'Rajesh');
          await tester.pumpAndSettle();
          await tester.tap(find.text('Rajesh Iyer'));
          await tester.pumpAndSettle();
          for (final tab in ['Visits', 'Services', 'Payments']) {
            await tester.tap(find.widgetWithText(Tab, tab));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: tab);
          }
          await tester.pageBack();
          await tester.pumpAndSettle();

          await openTab(tester, 'Today');
          await tester.tap(find.text('NEXT PATIENT'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.tap(find.byTooltip('Back'));
          await tester.pumpAndSettle();

          await tester.tap(find.byTooltip('Add appointment'));
          await tester.pumpAndSettle();
          expect(find.text('New appointment'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
