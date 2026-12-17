import '../utils/formatters.dart';

class Patient {
  const Patient({
    required this.id,
    this.remoteId,
    required this.name,
    required this.phone,
    required this.email,
    required this.dateOfBirth,
    required this.gender,
    this.alerts = const [],
  });

  final int id;
  final String? remoteId;
  final String name;
  final String phone;
  final String email;
  final DateTime? dateOfBirth;
  final String gender;

  /// Medical alerts such as allergies, shown prominently to the dentist.
  final List<String> alerts;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  String get initials => initialsOf(name);

  /// e.g. "+91 98XXX XX210": enough to recognise, not enough to misuse.
  String get maskedPhone {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return phone;
    final local = digits.substring(digits.length - 10);
    return '+91 ${local.substring(0, 2)}XXX XX${local.substring(7)}';
  }

  String get genderShort => gender.isEmpty ? '' : gender[0];

  int ageOn(DateTime today) {
    final dob = dateOfBirth;
    if (dob == null) return 0;
    var age = today.year - dob.year;
    if (today.month < dob.month ||
        (today.month == dob.month && today.day < dob.day)) {
      age--;
    }
    return age;
  }

  String ageLabel(DateTime today) =>
      dateOfBirth == null ? '' : '${ageOn(today)} yrs';
}
