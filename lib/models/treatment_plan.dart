import 'dental_service.dart';
import 'patient.dart';

/// A treatment that needs several sittings, e.g. a root canal.
class TreatmentPlan {
  const TreatmentPlan({
    required this.patient,
    required this.service,
    required this.title,
    required this.totalSittings,
  });

  final Patient patient;
  final DentalService service;
  final String title;
  final int totalSittings;
}
