import '../utils/formatters.dart';

class Doctor {
  const Doctor({
    required this.name,
    required this.credentials,
    required this.specialty,
    required this.experienceYears,
    required this.rating,
    required this.reviewCount,
    required this.patientsTreated,
    required this.bio,
    required this.qualifications,
    required this.languages,
  });

  final String name;

  /// e.g. "BDS, MDS (Prosthodontics)".
  final String credentials;
  final String specialty;
  final int experienceYears;
  final double rating;
  final int reviewCount;
  final String patientsTreated;
  final String bio;
  final List<String> qualifications;
  final List<String> languages;

  String get initials => initialsOf(name);
}
