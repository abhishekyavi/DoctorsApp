import '../models/appointment.dart';
import '../utils/formatters.dart';

/// User-facing error returned by a [PracticeBackend] call.
class PracticeApiException implements Exception {
  const PracticeApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

class StaffOtpChallenge {
  const StaffOtpChallenge({required this.message, this.devCode});

  final String message;

  /// Non-null when the backend reports `devMode: true`.
  final String? devCode;
}

class StaffProfile {
  const StaffProfile({
    required this.staffUserId,
    required this.fullName,
    required this.phone,
    required this.role,
    required this.clinicSlug,
    required this.clinicName,
    required this.bookingPrefix,
    required this.timezone,
    this.doctorId,
    this.doctorName,
    this.qualifications,
    this.specialty,
  });

  final String staffUserId;
  final String fullName;
  final String phone;
  final String role;
  final String clinicSlug;
  final String clinicName;
  final String bookingPrefix;
  final String timezone;
  final String? doctorId;
  final String? doctorName;
  final String? qualifications;
  final String? specialty;

  String get displayName => doctorName ?? fullName;

  String get initials => initialsOf(displayName);
}

class RecentVisit {
  const RecentVisit({
    required this.id,
    required this.bookingCode,
    required this.dateTime,
    required this.status,
    required this.serviceName,
    required this.doctorName,
  });

  final String id;
  final String bookingCode;
  final DateTime dateTime;
  final AppointmentStatus status;
  final String serviceName;
  final String doctorName;
}

class AppointmentDetail {
  const AppointmentDetail({
    required this.appointment,
    required this.recentVisits,
  });

  final Appointment appointment;
  final List<RecentVisit> recentVisits;
}

/// Abstraction over the practice data source (in-memory demo vs live staff API).
abstract class PracticeBackend {
  bool get isDemo;
  bool get requiresOtp;
  bool get supportsBilling;
  bool get supportsBooking;
  String get clinicSlug;

  Future<StaffOtpChallenge> requestOtp(String phone);
  Future<StaffProfile> verifyOtp(String phone, String otp);
  Future<StaffProfile> fetchMe();
  Future<List<Appointment>> fetchAppointments({
    required DateTime from,
    required DateTime to,
  });
  Future<AppointmentDetail> fetchAppointmentDetail(String remoteId);
  Future<Appointment> updateStatus(
    String remoteId,
    AppointmentStatus status, {
    String? reason,
  });
  void clearSession();
}
