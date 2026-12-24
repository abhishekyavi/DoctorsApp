import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../models/appointment.dart';
import '../models/dental_service.dart';
import '../models/patient.dart';
import 'demo_data.dart';
import 'practice_backend.dart';

/// Talks to the backend's staff API (`/api/clinics/{slug}/staff/**`).
class ApiPracticeBackend implements PracticeBackend {
  ApiPracticeBackend({
    required this.baseUrl,
    required this.clinicSlug,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;

  @override
  final String clinicSlug;

  final http.Client _client;

  /// Kept in memory only; cleared on sign-out or 401.
  String? _token;

  @override
  bool get isDemo => false;

  @override
  bool get requiresOtp => true;

  @override
  bool get supportsBilling => false;

  @override
  bool get supportsBooking => false;

  @override
  void clearSession() {
    _token = null;
  }

  @override
  Future<StaffOtpChallenge> requestOtp(String phone) async {
    final body = await _send(
      'POST',
      '/api/clinics/$clinicSlug/staff/auth/otp/request',
      body: {'phone': phone},
    ) as Map<String, dynamic>;
    final devMode = body['devMode'] == true;
    return StaffOtpChallenge(
      message: body['message'] as String? ?? 'OTP sent.',
      devCode: devMode ? '123456' : null,
    );
  }

  @override
  Future<StaffProfile> verifyOtp(String phone, String otp) async {
    final body = await _send(
      'POST',
      '/api/clinics/$clinicSlug/staff/auth/otp/verify',
      body: {'phone': phone, 'otp': otp},
    ) as Map<String, dynamic>;
    _token = body['token'] as String;
    return fetchMe();
  }

  @override
  Future<StaffProfile> fetchMe() async {
    final body = await _send(
      'GET',
      '/api/clinics/$clinicSlug/staff/me',
      auth: true,
    ) as Map<String, dynamic>;
    return parseStaffProfile(body);
  }

  @override
  Future<List<Appointment>> fetchAppointments({
    required DateTime from,
    required DateTime to,
  }) async {
    final body = await _send(
      'GET',
      '/api/clinics/$clinicSlug/staff/appointments',
      auth: true,
      query: {
        'from': _isoDate(from),
        'to': _isoDate(to),
      },
    ) as List<dynamic>;
    return [
      for (final item in body)
        parseStaffAppointment(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<AppointmentDetail> fetchAppointmentDetail(String remoteId) async {
    final body = await _send(
      'GET',
      '/api/clinics/$clinicSlug/staff/appointments/$remoteId',
      auth: true,
    ) as Map<String, dynamic>;
    return parseAppointmentDetail(body);
  }

  @override
  Future<Appointment> updateStatus(
    String remoteId,
    AppointmentStatus status, {
    String? reason,
  }) async {
    final body = await _send(
      'POST',
      '/api/clinics/$clinicSlug/staff/appointments/$remoteId/status',
      auth: true,
      body: {
        'status': appointmentStatusToApi(status),
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
    ) as Map<String, dynamic>;
    return parseStaffAppointment(body);
  }

  Future<Object?> _send(
    String method,
    String path, {
    Object? body,
    bool auth = false,
    Map<String, String>? query,
  }) async {
    final request = http.Request(
      method,
      Uri.parse(baseUrl).replace(path: path, queryParameters: query),
    );
    request.headers['Accept'] = 'application/json';
    if (auth && _token != null) {
      request.headers['Authorization'] = 'Bearer $_token';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final http.Response response;
    try {
      response = await http.Response.fromStream(await _client.send(request));
    } on http.ClientException {
      throw PracticeApiException(
        "Can't reach the clinic server at $baseUrl. Is the backend running?",
      );
    }
    final decoded = response.body.isEmpty
        ? null
        : jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode == 401 && auth) {
      _token = null;
    }
    if (response.statusCode >= 400) {
      throw PracticeApiException(
        _errorMessage(decoded) ??
            'Something went wrong (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }
    return decoded;
  }

  /// Backend errors are RFC 7807 problem details, optionally with field errors.
  static String? _errorMessage(Object? body) {
    if (body is! Map<String, dynamic>) {
      return null;
    }
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      return errors.values.first.toString();
    }
    return body['detail'] as String? ?? body['title'] as String?;
  }

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}'
      '-${d.day.toString().padLeft(2, '0')}';
}

/// Parses `GET /staff/me` JSON into a [StaffProfile].
StaffProfile parseStaffProfile(Map<String, dynamic> json) {
  final doctor = json['doctor'] as Map<String, dynamic>?;
  final clinic = json['clinic'] as Map<String, dynamic>;
  return StaffProfile(
    staffUserId: json['staffUserId'] as String,
    fullName: json['fullName'] as String,
    phone: json['phone'] as String? ?? '',
    role: json['role'] as String,
    clinicSlug: clinic['slug'] as String,
    clinicName: clinic['name'] as String,
    bookingPrefix: clinic['bookingPrefix'] as String? ?? '',
    timezone: clinic['timezone'] as String? ?? 'Asia/Kolkata',
    doctorId: doctor?['id'] as String?,
    doctorName: doctor?['displayName'] as String?,
    qualifications: doctor?['qualifications'] as String?,
    specialty: doctor?['specialty'] as String?,
  );
}

/// Parses a `StaffAppointmentView` JSON object into an [Appointment].
Appointment parseStaffAppointment(Map<String, dynamic> json) {
  final serviceJson = json['service'] as Map<String, dynamic>;
  final doctorJson = json['doctor'] as Map<String, dynamic>;
  final patientJson = json['patient'] as Map<String, dynamic>;
  final clinicJson = json['clinic'] as Map<String, dynamic>?;

  final patientRemoteId = patientJson['id'] as String;
  final rawGender = patientJson['gender'] as String? ?? 'undisclosed';
  final genderLabel = switch (rawGender.toLowerCase()) {
    'female' => 'Female',
    'male' => 'Male',
    'other' => 'Other',
    _ => 'Undisclosed',
  };
  final dobRaw = patientJson['dateOfBirth'] as String?;
  final alerts = [
    for (final a in (patientJson['alerts'] as List<dynamic>? ?? const []))
      a.toString(),
  ];

  final patient = Patient(
    id: _stableIntId(patientRemoteId),
    remoteId: patientRemoteId,
    name: patientJson['name'] as String,
    phone: patientJson['phone'] as String? ?? '',
    email: '',
    dateOfBirth: dobRaw == null ? null : DateTime.tryParse(dobRaw),
    gender: genderLabel,
    alerts: alerts,
  );

  final serviceName = serviceJson['name'] as String;
  final durationMinutes = (serviceJson['durationMinutes'] as num).toInt();
  final matched = dentalServices
      .where((s) => s.name.toLowerCase() == serviceName.toLowerCase())
      .firstOrNull;
  final service = DentalService(
    id: matched?.id ?? _stableIntId(serviceJson['code'] as String? ?? serviceName),
    name: serviceName,
    category: matched?.category ?? ServiceCategory.general,
    icon: matched?.icon ?? Icons.medical_services_outlined,
    summary: matched?.summary ?? serviceName,
    description: matched?.description ?? serviceName,
    durationMinutes: durationMinutes,
    price: 0,
    priceRange: '',
    steps: matched?.steps ?? const [],
    faqs: matched?.faqs ?? const [],
  );

  return Appointment(
    id: json['bookingCode'] as String,
    remoteId: json['id'] as String,
    patient: patient,
    service: service,
    dateTime: wallClock(json['startsAt'] as String),
    visitType: json['visitType'] == 'follow_up'
        ? VisitType.followUp
        : VisitType.firstVisit,
    status: appointmentStatusFromApi(json['status'] as String),
    chair: 1,
    concern: json['concern'] as String?,
    isFirstVisit: json['isFirstVisit'] as bool?,
    doctorName: doctorJson['name'] as String?,
    clinicName: clinicJson?['name'] as String?,
  );
}

/// Parses a `StaffAppointmentDetailView` JSON object.
AppointmentDetail parseAppointmentDetail(Map<String, dynamic> json) {
  final appointment = parseStaffAppointment(json);
  final visits = [
    for (final v in (json['recentVisits'] as List<dynamic>? ?? const []))
      _parseRecentVisit(v as Map<String, dynamic>),
  ];
  return AppointmentDetail(appointment: appointment, recentVisits: visits);
}

RecentVisit _parseRecentVisit(Map<String, dynamic> json) {
  return RecentVisit(
    id: json['id'] as String,
    bookingCode: json['bookingCode'] as String,
    dateTime: wallClock(json['startsAt'] as String),
    status: appointmentStatusFromApi(json['status'] as String),
    serviceName: json['serviceName'] as String,
    doctorName: json['doctorName'] as String,
  );
}

AppointmentStatus appointmentStatusFromApi(String value) => switch (value) {
      'scheduled' => AppointmentStatus.scheduled,
      'checked_in' => AppointmentStatus.checkedIn,
      'in_chair' => AppointmentStatus.inChair,
      'completed' => AppointmentStatus.completed,
      'no_show' => AppointmentStatus.noShow,
      'cancelled' => AppointmentStatus.cancelled,
      _ => AppointmentStatus.scheduled,
    };

String appointmentStatusToApi(AppointmentStatus status) => switch (status) {
      AppointmentStatus.scheduled => 'scheduled',
      AppointmentStatus.checkedIn => 'checked_in',
      AppointmentStatus.inChair => 'in_chair',
      AppointmentStatus.completed => 'completed',
      AppointmentStatus.noShow => 'no_show',
      AppointmentStatus.cancelled => 'cancelled',
    };

/// The clinic's local time from `2026-12-16T10:00:00+05:30`, ignoring the
/// offset, so times show as the clinic sees them on any device.
DateTime wallClock(String iso) {
  final match = RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(:\d{2}(\.\d+)?)?')
      .firstMatch(iso);
  return DateTime.parse(match?.group(0) ?? iso);
}

int _stableIntId(String input) {
  var hash = 0x811c9dc5;
  for (final code in input.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash == 0 ? 1 : hash;
}
