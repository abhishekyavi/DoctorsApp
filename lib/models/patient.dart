import '../utils/formatters.dart';

class Patient {
  const Patient({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.dateOfBirth,
    required this.gender,
    this.alerts = const [],
  });

  final int id;
  final String name;
  final String phone;
  final String email;
  final DateTime dateOfBirth;
  final String gender;

  /// Medical alerts such as allergies, shown prominently to the dentist.
  final List<String> alerts;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  String get initials => initialsOf(name);

  /// e.g. "+91 98XXX XX210": enough to recognise, not enough to misuse.
  String get maskedPhone {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    final local = digits.substring(digits.length - 10);
    return '+91 ${local.substring(0, 2)}XXX XX${local.substring(7)}';
  }

  String get genderShort => gender.isEmpty ? '' : gender[0];

  int ageOn(DateTime today) {
    var age = today.year - dateOfBirth.year;
    if (today.month < dateOfBirth.month ||
        (today.month == dateOfBirth.month && today.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }
}
