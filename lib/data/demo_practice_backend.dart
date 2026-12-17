import '../models/appointment.dart';
import 'demo_data.dart';
import 'demo_generator.dart';
import 'practice_backend.dart';

/// In-memory demo backend wrapping [generateDemoData] for offline demos,
/// widget tests and screenshots.
class DemoPracticeBackend implements PracticeBackend {
  DemoPracticeBackend({DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  DemoDataset? _cache;

  DemoDataset generate() {
    _cache = generateDemoData(_clock());
    return _cache!;
  }

  DemoDataset get current => _cache ?? generate();

  @override
  bool get isDemo => true;

  @override
  bool get requiresOtp => false;

  @override
  bool get supportsBilling => true;

  @override
  bool get supportsBooking => true;

  @override
  String get clinicSlug => 'brightsmile';

  StaffProfile get demoProfile => const StaffProfile(
        staffUserId: 'demo-staff',
        fullName: 'Dr. Ananya Kulkarni',
        phone: '+919900000001',
        role: 'owner',
        clinicSlug: 'brightsmile',
        clinicName: clinicName,
        bookingPrefix: 'BS',
        timezone: 'Asia/Kolkata',
        doctorId: 'demo-doctor',
        doctorName: 'Dr. Ananya Kulkarni',
        qualifications: 'BDS, MDS (Prosthodontics)',
        specialty: 'Dentist & Prosthodontist',
      );

  @override
  Future<StaffOtpChallenge> requestOtp(String phone) async =>
      const StaffOtpChallenge(message: 'Demo mode', devCode: '123456');

  @override
  Future<StaffProfile> verifyOtp(String phone, String otp) async => demoProfile;

  @override
  Future<StaffProfile> fetchMe() async => demoProfile;

  @override
  Future<List<Appointment>> fetchAppointments({
    required DateTime from,
    required DateTime to,
  }) async =>
      current.appointments;

  @override
  Future<AppointmentDetail> fetchAppointmentDetail(String remoteId) async {
    final appt = current.appointments.firstWhere((a) => a.id == remoteId);
    return AppointmentDetail(appointment: appt, recentVisits: const []);
  }

  @override
  Future<Appointment> updateStatus(
    String remoteId,
    AppointmentStatus status, {
    String? reason,
  }) async {
    final appt = current.appointments.firstWhere((a) => a.id == remoteId);
    return appt.copyWith(status: status);
  }

  @override
  void clearSession() {}
}
