import 'dental_service.dart';
import 'patient.dart';

enum VisitType {
  firstVisit('First visit'),
  followUp('Follow-up');

  const VisitType(this.label);

  final String label;
}

enum AppointmentStatus {
  scheduled('Scheduled'),
  checkedIn('Checked in'),
  inChair('In chair'),
  completed('Completed'),
  noShow('No-show'),
  cancelled('Cancelled');

  const AppointmentStatus(this.label);

  final String label;

  /// Still expected to happen (or happening now).
  bool get isOpen => this == scheduled || this == checkedIn || this == inChair;

  /// Takes up the dentist's time.
  bool get blocksSlot => this != cancelled && this != noShow;
}

class Appointment {
  const Appointment({
    required this.id,
    this.remoteId,
    required this.patient,
    required this.service,
    required this.dateTime,
    required this.visitType,
    required this.status,
    required this.chair,
    this.concern,
    this.note,
    this.sitting,
    this.totalSittings,
    this.isFirstVisit,
    this.doctorName,
    this.clinicName,
  });

  /// Booking ID, e.g. "BS-3012" or "FM-1001".
  final String id;

  /// Backend UUID when loaded from the API; null in demo mode.
  final String? remoteId;
  final Patient patient;
  final DentalService service;
  final DateTime dateTime;
  final VisitType visitType;
  final AppointmentStatus status;
  final int chair;
  final String? concern;

  /// The dentist's clinical note after the visit.
  final String? note;

  /// For multi-sitting treatments, e.g. sitting 2 of 3.
  final int? sitting;
  final int? totalSittings;

  /// From the staff API (`isFirstVisit`); null in demo mode.
  final bool? isFirstVisit;

  /// Treating doctor's display name from the API.
  final String? doctorName;

  /// Clinic branch name from the API (`clinic.name`); null in demo mode.
  final String? clinicName;

  DateTime get endTime =>
      dateTime.add(Duration(minutes: service.durationMinutes));

  String? get sittingLabel => sitting == null || totalSittings == null
      ? null
      : 'Sitting $sitting of $totalSittings';

  Appointment copyWith({AppointmentStatus? status}) => Appointment(
        id: id,
        remoteId: remoteId,
        patient: patient,
        service: service,
        dateTime: dateTime,
        visitType: visitType,
        status: status ?? this.status,
        chair: chair,
        concern: concern,
        note: note,
        sitting: sitting,
        totalSittings: totalSittings,
        isFirstVisit: isFirstVisit,
        doctorName: doctorName,
        clinicName: clinicName,
      );
}
