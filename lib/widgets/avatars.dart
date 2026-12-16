import 'package:material_ui/material_ui.dart';

import '../models/patient.dart';
import '../theme/app_theme.dart';

/// Initials on a gradient circle, optionally with a glowing ring.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.initials,
    required this.color,
    this.size = 48,
    this.ring = false,
  });

  final String initials;
  final Color color;
  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final face = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, Colors.white, 0.25)!, color],
        ),
      ),
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: size * 0.36,
          decoration: TextDecoration.none,
          fontFamily: 'Poppins',
        ),
      ),
    );
    if (!ring) {
      return face;
    }
    return Container(
      padding: EdgeInsets.all(size * 0.05),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(
          colors: [
            AppColors.primaryLight,
            AppColors.violet,
            AppColors.aqua,
            AppColors.primaryLight,
          ],
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(size * 0.04),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        child: face,
      ),
    );
  }
}

Color patientColor(Patient patient) =>
    AppColors.avatarPalette[(patient.id - 1) % AppColors.avatarPalette.length];

class PatientAvatar extends StatelessWidget {
  const PatientAvatar({
    super.key,
    required this.patient,
    this.size = 44,
    this.hero = false,
    this.ring = false,
  });

  final Patient patient;
  final double size;
  final bool hero;
  final bool ring;

  static Object heroTag(Patient patient) => 'patient-avatar-${patient.id}';

  @override
  Widget build(BuildContext context) {
    final avatar = InitialsAvatar(
      initials: patient.initials,
      color: patientColor(patient),
      size: size,
      ring: ring,
    );
    // The Material keeps the text styled while the Hero flies in the overlay.
    return hero
        ? Hero(
            tag: heroTag(patient),
            child: Material(type: MaterialType.transparency, child: avatar),
          )
        : avatar;
  }
}
