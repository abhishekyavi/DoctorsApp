import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/data/api_practice_backend.dart';
import 'package:hello_world/data/practice_backend.dart';
import 'package:hello_world/main.dart';
import 'package:hello_world/models/appointment.dart';
import 'package:hello_world/state/practice_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> _sampleAppointmentJson({
  String id = '11111111-1111-1111-1111-000000000001',
  String bookingCode = 'FM-1001',
  String startsAt = '2026-12-16T11:00:00+05:30',
  String status = 'scheduled',
  String patientId = '22222222-2222-2222-2222-000000000001',
  String patientName = 'Aarav Mehta',
  String? dateOfBirth = '1994-05-12',
  String? clinicName = 'Koramangala Branch',
}) =>
    {
      'id': id,
      'bookingCode': bookingCode,
      'startsAt': startsAt,
      'endsAt': '2026-12-16T11:30:00+05:30',
      'status': status,
      'visitType': 'first_visit',
      'source': 'patient_app',
      'concern': 'Wisdom tooth pain',
      'service': {
        'code': 'consult',
        'name': 'Dental Consultation',
        'durationMinutes': 30,
      },
      'doctor': {
        'id': '33333333-3333-3333-3333-000000000004',
        'name': 'Dr. Sunil Dutt',
      },
      'patient': {
        'id': patientId,
        'name': patientName,
        'phone': '+919876543210',
        'gender': 'male',
        'dateOfBirth': dateOfBirth,
        'alerts': ['Penicillin allergy'],
      },
      if (clinicName != null)
        'clinic': {
          'id': '44444444-4444-4444-4444-000000000001',
          'name': clinicName,
          'city': 'Bengaluru',
        },
      'isFirstVisit': true,
    };

class _FakePracticeBackend implements PracticeBackend {
  _FakePracticeBackend({
    required this.profile,
    List<Appointment>? initialAppointments,
  }) : appointments = List.of(initialAppointments ?? const []);

  final StaffProfile profile;
  List<Appointment> appointments;
  bool failNextFetch = false;
  bool failUnauthorized = false;
  bool sessionCleared = false;
  final List<(String, AppointmentStatus)> statusUpdates = [];

  @override
  bool get isDemo => false;

  @override
  bool get requiresOtp => true;

  @override
  bool get supportsBilling => false;

  @override
  bool get supportsBooking => false;

  @override
  String get clinicSlug => profile.clinicSlug;

  @override
  void clearSession() {
    sessionCleared = true;
  }

  @override
  Future<StaffOtpChallenge> requestOtp(String phone) async =>
      const StaffOtpChallenge(message: 'OTP sent.', devCode: '123456');

  @override
  Future<StaffProfile> verifyOtp(String phone, String otp) async {
    if (otp != '123456') {
      throw const PracticeApiException('Invalid OTP', statusCode: 401);
    }
    return profile;
  }

  @override
  Future<StaffProfile> fetchMe() async => profile;

  @override
  Future<List<Appointment>> fetchAppointments({
    required DateTime from,
    required DateTime to,
  }) async {
    if (failUnauthorized) {
      failUnauthorized = false;
      throw const PracticeApiException('Unauthorized', statusCode: 401);
    }
    if (failNextFetch) {
      failNextFetch = false;
      throw const PracticeApiException('Server unavailable', statusCode: 503);
    }
    return List.of(appointments);
  }

  @override
  Future<AppointmentDetail> fetchAppointmentDetail(String remoteId) async {
    final appt = appointments.firstWhere((a) => a.remoteId == remoteId);
    return AppointmentDetail(
      appointment: appt,
      recentVisits: [
        RecentVisit(
          id: 'prev-1',
          bookingCode: 'FM-0999',
          dateTime: DateTime(2026, 11, 10, 10, 0),
          status: AppointmentStatus.completed,
          serviceName: 'Dental Consultation',
          doctorName: 'Dr. Sunil Dutt',
        ),
      ],
    );
  }

  @override
  Future<Appointment> updateStatus(
    String remoteId,
    AppointmentStatus status, {
    String? reason,
  }) async {
    statusUpdates.add((remoteId, status));
    final idx = appointments.indexWhere((a) => a.remoteId == remoteId);
    appointments[idx] = appointments[idx].copyWith(status: status);
    return appointments[idx];
  }
}

const _drSunilProfile = StaffProfile(
  staffUserId: '88888888-8888-8888-8888-000000000004',
  fullName: 'Dr. Sunil Dutt',
  phone: '+919900000004',
  role: 'owner',
  clinicSlug: 'faciomax',
  clinicName: 'FacioMax Dental & Maxillofacial Clinic',
  bookingPrefix: 'FM',
  timezone: 'Asia/Kolkata',
  doctorId: '33333333-3333-3333-3333-000000000004',
  doctorName: 'Dr. Sunil Dutt',
  qualifications: 'BDS, MDS (Oral & Maxillofacial Surgery)',
  specialty: 'Oral & Maxillofacial Surgeon',
);

void main() {
  group('API JSON mapping', () {
    test('wallClock preserves clinic local wall time regardless of offset', () {
      final dt = wallClock('2026-12-16T11:30:00+05:30');
      expect(dt, DateTime(2026, 12, 16, 11, 30));
    });

    test('parseStaffProfile maps doctor and clinic fields', () {
      final profile = parseStaffProfile({
        'staffUserId': 'staff-1',
        'fullName': 'Dr. Sunil Dutt',
        'phone': '+919900000004',
        'role': 'owner',
        'doctor': {
          'id': 'doc-4',
          'displayName': 'Dr. Sunil Dutt',
          'qualifications': 'BDS, MDS',
          'specialty': 'Maxillofacial Surgeon',
        },
        'clinic': {
          'slug': 'faciomax',
          'name': 'FacioMax Clinic',
          'bookingPrefix': 'FM',
          'timezone': 'Asia/Kolkata',
        },
      });
      expect(profile.displayName, 'Dr. Sunil Dutt');
      expect(profile.clinicSlug, 'faciomax');
      expect(profile.bookingPrefix, 'FM');
      expect(profile.doctorId, 'doc-4');
    });

    test('parseStaffAppointment maps patient, service, status and null DOB', () {
      final appt = parseStaffAppointment(
        _sampleAppointmentJson(status: 'in_chair', dateOfBirth: null),
      );
      expect(appt.id, 'FM-1001');
      expect(appt.remoteId, '11111111-1111-1111-1111-000000000001');
      expect(appt.status, AppointmentStatus.inChair);
      expect(appt.dateTime, DateTime(2026, 12, 16, 11, 0));
      expect(appt.patient.name, 'Aarav Mehta');
      expect(appt.patient.dateOfBirth, isNull);
      expect(appt.patient.ageLabel(DateTime(2026, 12, 16)), isEmpty);
      expect(appt.patient.alerts, ['Penicillin allergy']);
      expect(appt.isFirstVisit, isTrue);
      expect(appt.doctorName, 'Dr. Sunil Dutt');
    });

    test('parseAppointmentDetail maps recentVisits', () {
      final detail = parseAppointmentDetail({
        ..._sampleAppointmentJson(),
        'recentVisits': [
          {
            'id': 'v1',
            'bookingCode': 'FM-0900',
            'startsAt': '2026-11-01T10:00:00+05:30',
            'status': 'completed',
            'serviceName': 'Dental Consultation',
            'doctorName': 'Dr. Sunil Dutt',
          },
        ],
      });
      expect(detail.appointment.id, 'FM-1001');
      expect(detail.recentVisits, hasLength(1));
      expect(detail.recentVisits.first.bookingCode, 'FM-0900');
      expect(detail.recentVisits.first.status, AppointmentStatus.completed);
    });

    test('ApiPracticeBackend parses RFC 7807 errors and clears token on 401',
        () async {
      var calls = 0;
      final client = MockClient((request) async {
        calls++;
        if (request.url.path.endsWith('/otp/request')) {
          return http.Response(
            jsonEncode({'message': 'OTP sent.', 'devMode': true}),
            200,
          );
        }
        if (request.url.path.endsWith('/otp/verify')) {
          return http.Response(
            jsonEncode({'token': 'jwt-token', 'expiresAt': '2026-12-17T00:00:00Z'}),
            200,
          );
        }
        if (request.url.path.endsWith('/staff/me')) {
          return http.Response(
            jsonEncode({
              'staffUserId': 's1',
              'fullName': 'Dr. Sunil Dutt',
              'phone': '+919900000004',
              'role': 'owner',
              'clinic': {
                'slug': 'faciomax',
                'name': 'FacioMax',
                'bookingPrefix': 'FM',
                'timezone': 'Asia/Kolkata',
              },
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'title': 'Unauthorized',
            'status': 401,
            'detail': 'Session expired.',
          }),
          401,
        );
      });

      final backend = ApiPracticeBackend(
        baseUrl: 'http://localhost:8080',
        clinicSlug: 'faciomax',
        client: client,
      );
      final challenge = await backend.requestOtp('+919900000004');
      expect(challenge.devCode, '123456');

      final profile = await backend.verifyOtp('+919900000004', '123456');
      expect(profile.clinicSlug, 'faciomax');

      await expectLater(
        () => backend.fetchAppointments(
          from: DateTime(2026, 12, 16),
          to: DateTime(2026, 12, 16),
        ),
        throwsA(
          isA<PracticeApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.message, 'message', 'Session expired.'),
        ),
      );
      expect(calls, 4);
    });
  });

  group('PracticeStore with fake backend', () {
    test('OTP login loads profile, appointments, patients and status updates',
        () async {
      final appt = parseStaffAppointment(_sampleAppointmentJson());
      final fake = _FakePracticeBackend(
        profile: _drSunilProfile,
        initialAppointments: [appt],
      );
      final store = PracticeStore(
        clock: () => DateTime(2026, 12, 16, 10, 0),
        backend: fake,
      );

      expect(store.isDemo, isFalse);
      expect(store.supportsBilling, isFalse);
      expect(store.supportsBooking, isFalse);
      expect(store.appointments, isEmpty);

      await store.verifyOtp('+919900000004', '123456');
      expect(store.doctorDisplayName, 'Dr. Sunil Dutt');
      expect(store.clinicDisplayName, 'FacioMax Dental & Maxillofacial Clinic');
      expect(store.appointments, hasLength(1));
      expect(store.patients.map((p) => p.name), ['Aarav Mehta']);

      await store.checkInAsync('FM-1001');
      expect(store.appointmentById('FM-1001').status, AppointmentStatus.checkedIn);

      await store.startVisitAsync('FM-1001');
      expect(store.appointmentById('FM-1001').status, AppointmentStatus.inChair);

      await store.completeAsync('FM-1001');
      expect(store.appointmentById('FM-1001').status, AppointmentStatus.completed);
      expect(fake.statusUpdates.map((u) => u.$2), [
        AppointmentStatus.checkedIn,
        AppointmentStatus.inChair,
        AppointmentStatus.completed,
      ]);

      final detail = await store.loadAppointmentDetail('FM-1001');
      expect(detail?.recentVisits, hasLength(1));
    });

    test('sets error on failure, recovers on refresh, and flags 401 expiry',
        () async {
      final fake = _FakePracticeBackend(
        profile: _drSunilProfile,
        initialAppointments: [parseStaffAppointment(_sampleAppointmentJson())],
      );
      final store = PracticeStore(
        clock: () => DateTime(2026, 12, 16, 10, 0),
        backend: fake,
      );
      await store.verifyOtp('+919900000004', '123456');

      fake.failNextFetch = true;
      await store.refresh();
      expect(store.error, 'Server unavailable');
      expect(store.sessionExpired, isFalse);

      await store.refresh();
      expect(store.error, isNull);

      fake.failUnauthorized = true;
      await store.refresh();
      expect(store.sessionExpired, isTrue);
      expect(fake.sessionCleared, isTrue);
    });

    testWidgets('API mode sign-in shows dev OTP hint and hides billing', (
      tester,
    ) async {
      final fake = _FakePracticeBackend(
        profile: _drSunilProfile,
        initialAppointments: [parseStaffAppointment(_sampleAppointmentJson())],
      );
      await tester.pumpWidget(
        PracticeApp(
          clock: () => DateTime(2026, 12, 16, 10, 0),
          backend: fake,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Staff sign-in'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '+919900000004');
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();

      expect(find.text('Local backend: use 123456'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, '123456');
      await tester.tap(find.text('Verify & Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Dr. Sunil Dutt'), findsOneWidget);
      expect(find.text('Aarav Mehta'), findsWidgets);
      expect(find.byTooltip('Add appointment'), findsNothing);
    });

    test('marking no-show decrements bookedCountOn and todaysCount', () async {
      final day = DateTime(2026, 12, 18);
      final fake = _FakePracticeBackend(
        profile: _drSunilProfile,
        initialAppointments: [
          parseStaffAppointment({
            ..._sampleAppointmentJson(),
            'id': 'a1',
            'bookingCode': 'FM-1001',
            'startsAt': '2026-12-18T09:00:00+05:30',
            'endsAt': '2026-12-18T09:30:00+05:30',
          }),
          parseStaffAppointment({
            ..._sampleAppointmentJson(),
            'id': 'a2',
            'bookingCode': 'FM-1002',
            'startsAt': '2026-12-18T09:30:00+05:30',
            'endsAt': '2026-12-18T10:00:00+05:30',
          }),
          parseStaffAppointment({
            ..._sampleAppointmentJson(),
            'id': 'a3',
            'bookingCode': 'FM-1003',
            'startsAt': '2026-12-18T10:00:00+05:30',
            'endsAt': '2026-12-18T10:30:00+05:30',
          }),
        ],
      );
      final store = PracticeStore(
        clock: () => DateTime(2026, 12, 18, 8, 30),
        backend: fake,
      );
      await store.verifyOtp('+919900000004', '123456');

      expect(store.bookedCountOn(day), 3);
      expect(store.todaysCount, 3);

      await store.markNoShowAsync('FM-1001');
      expect(store.bookedCountOn(day), 2);
      expect(store.todaysCount, 2);
    });

    testWidgets(
      'API mode picks up newly booked appointments on resume and refresh button',
      (tester) async {
        final fake = _FakePracticeBackend(
          profile: _drSunilProfile,
          initialAppointments: [parseStaffAppointment(_sampleAppointmentJson())],
        );
        await tester.pumpWidget(
          PracticeApp(
            clock: () => DateTime(2026, 12, 16, 10, 0),
            backend: fake,
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, '+919900000004');
        await tester.tap(find.text('Send OTP'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).last, '123456');
        await tester.tap(find.text('Verify & Sign in'));
        await tester.pumpAndSettle();

        expect(find.text('Priya Nair'), findsNothing);

        // Simulate a patient booking a new appointment from clinicbook.
        fake.appointments.add(
          parseStaffAppointment({
            ..._sampleAppointmentJson(),
            'id': 'appt-new-1',
            'bookingCode': 'FM-1099',
            'startsAt': '2026-12-16T11:30:00+05:30',
            'endsAt': '2026-12-16T12:00:00+05:30',
            'patient': {
              'id': 'pat-2',
              'name': 'Priya Nair',
              'phone': '+919876543211',
              'gender': 'female',
              'dateOfBirth': '1993-02-14',
              'alerts': [],
            },
          }),
        );

        // Switching back to the app/tab triggers foreground refresh.
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();
        expect(find.text('Priya Nair'), findsWidgets);

        // Manual refresh button also picks up subsequent bookings.
        fake.appointments.add(
          parseStaffAppointment({
            ..._sampleAppointmentJson(),
            'id': 'appt-new-2',
            'bookingCode': 'FM-1100',
            'startsAt': '2026-12-16T12:00:00+05:30',
            'endsAt': '2026-12-16T12:30:00+05:30',
            'patient': {
              'id': 'pat-3',
              'name': 'Rohan Kulkarni',
              'phone': '+919876543212',
              'gender': 'male',
              'dateOfBirth': '1988-09-01',
              'alerts': [],
            },
          }),
        );
        await tester.tap(find.byTooltip('Refresh appointments'));
        await tester.pumpAndSettle();
        expect(find.text('Rohan Kulkarni'), findsWidgets);
      },
    );

    testWidgets('parses clinic name and shows branch on tile and detail screen',
        (tester) async {
      final parsed = parseStaffAppointment(
        _sampleAppointmentJson(clinicName: 'Koramangala Branch'),
      );
      expect(parsed.clinicName, 'Koramangala Branch');
      expect(
        parseStaffAppointment(_sampleAppointmentJson(clinicName: null))
            .clinicName,
        isNull,
      );

      final fake = _FakePracticeBackend(
        profile: _drSunilProfile,
        initialAppointments: [parsed],
      );
      await tester.pumpWidget(
        PracticeApp(
          clock: () => DateTime(2026, 12, 16, 10, 0),
          backend: fake,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, '+919900000004');
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '123456');
      await tester.tap(find.text('Verify & Sign in'));
      await tester.pumpAndSettle();

      // Shown on appointment list tile
      expect(find.text('Koramangala Branch'), findsWidgets);

      // Open appointment detail screen and verify Branch row
      await tester.tap(find.text('Aarav Mehta').first);
      await tester.pumpAndSettle();
      expect(find.text('Branch'), findsOneWidget);
      expect(find.text('Koramangala Branch'), findsOneWidget);
    });

    testWidgets(
        'schedule shows every branch, same-time bookings and off-grid times',
        (tester) async {
      // Same doctor, same slot, two branches; plus an evening booking that
      // starts outside the standard 30-minute grid.
      final madiwala = parseStaffAppointment(_sampleAppointmentJson(
        id: 'a-1',
        bookingCode: 'FM-2001',
        startsAt: '2026-12-16T11:00:00+05:30',
        patientId: 'p-1',
        patientName: 'Aarav Mehta',
        clinicName: 'FacioMax Madiwala',
      ));
      final indiranagar = parseStaffAppointment(_sampleAppointmentJson(
        id: 'a-2',
        bookingCode: 'FM-2002',
        startsAt: '2026-12-16T11:00:00+05:30',
        patientId: 'p-2',
        patientName: 'Priya Nair',
        clinicName: 'FacioMax Indiranagar',
      ));
      final evening = parseStaffAppointment(_sampleAppointmentJson(
        id: 'a-3',
        bookingCode: 'FM-2003',
        startsAt: '2026-12-16T16:30:00+05:30',
        patientId: 'p-3',
        patientName: 'Rohan Kulkarni',
        clinicName: 'FacioMax Indiranagar',
      ));
      final fake = _FakePracticeBackend(
        profile: _drSunilProfile,
        initialAppointments: [madiwala, indiranagar, evening],
      );
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        PracticeApp(
          clock: () => DateTime(2026, 12, 16, 10, 0),
          backend: fake,
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '+919900000004');
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '123456');
      await tester.tap(find.text('Verify & Sign in'));
      await tester.pumpAndSettle();

      final store =
          PracticeScope.read(tester.element(find.byType(Scaffold).last));
      expect(store.branchNames, ['FacioMax Indiranagar', 'FacioMax Madiwala']);
      expect(
        store.appointmentsAt(
          DateTime(2026, 12, 16),
          const TimeOfDay(hour: 11, minute: 0),
        ),
        hasLength(2),
      );

      await tester.tap(find.text('Schedule'));
      await tester.pumpAndSettle();

      // All three bookings render, including the 4:30 PM off-grid one.
      expect(find.text('3 booked'), findsOneWidget);
      expect(find.text('Aarav Mehta'), findsOneWidget);
      expect(find.text('Priya Nair'), findsOneWidget);
      expect(find.text('Rohan Kulkarni'), findsOneWidget);
      expect(find.text('4:30 PM'), findsOneWidget);
      expect(find.text('All branches'), findsOneWidget);

      // Filtering to one branch hides the other branch's booking.
      await tester.tap(find.text('FacioMax Indiranagar').first);
      await tester.pumpAndSettle();
      expect(find.text('2 booked'), findsOneWidget);
      expect(find.text('Aarav Mehta'), findsNothing);
      expect(find.text('Priya Nair'), findsOneWidget);
      expect(find.text('Rohan Kulkarni'), findsOneWidget);
    });
  });
}
