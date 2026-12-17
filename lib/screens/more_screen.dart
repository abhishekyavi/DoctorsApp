import 'package:material_ui/material_ui.dart';

import '../data/demo_data.dart';
import '../state/practice_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/avatars.dart';
import '../widgets/fade_slide_route.dart';
import '../widgets/motion.dart';
import '../widgets/rating_stars.dart';
import '../widgets/section_header.dart';
import 'sign_in_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  Future<void> _reset(BuildContext context, PracticeStore store) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
          'All check-ins, payments and bookings made in this session '
          'will be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      store.reset();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Demo data reset')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = PracticeScope.of(context);
    final palette = context.palette;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.navBarClearance),
      children: [
        GradientHeader(
          child: Column(
            children: [
              const SizedBox(height: 8),
              InitialsAvatar(
                initials: initialsOf(store.doctorDisplayName),
                color: AppColors.primary,
                size: 80,
                ring: true,
              ),
              const SizedBox(height: 12),
              Text(
                store.doctorDisplayName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (store.doctorCredentials.isNotEmpty)
                Text(
                  store.doctorCredentials,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              if (store.isDemo) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    RatingStars(rating: dentist.rating, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '${dentist.rating} · ${dentist.reviewCount} reviews · '
                      '${dentist.experienceYears} yrs',
                      style:
                          const TextStyle(color: Colors.white, fontSize: 12.5),
                    ),
                  ],
                ),
              ] else if (store.bookingPrefix.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  '${store.clinicDisplayName} · Prefix ${store.bookingPrefix}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
              ],
            ],
          ),
        ),
        const SectionHeader(title: 'Appearance'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AppCard(
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                for (final (mode, label, icon) in const [
                  (ThemeMode.system, 'System', Icons.brightness_auto_rounded),
                  (ThemeMode.light, 'Light', Icons.light_mode_rounded),
                  (ThemeMode.dark, 'Dark', Icons.dark_mode_rounded),
                ])
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: store.themeMode == mode,
                      child: GestureDetector(
                        onTap: () => store.setThemeMode(mode),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            gradient: store.themeMode == mode
                                ? AppColors.brandGradient
                                : null,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                icon,
                                color: store.themeMode == mode
                                    ? Colors.white
                                    : palette.textSecondary,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: store.themeMode == mode
                                      ? Colors.white
                                      : palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SectionHeader(title: 'Practice'),
        FadeSlideIn(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const TintedIcon(
                        icon: Icons.schedule_rounded,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Text('Clinic hours', style: context.text.titleSmall),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final (days, hours) in clinicHours)
                    Padding(
                      padding: const EdgeInsets.only(left: 52, bottom: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(days, style: context.text.bodySmall),
                          ),
                          Text(
                            hours,
                            style: context.text.bodySmall?.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Divider(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const TintedIcon(
                        icon: Icons.location_on_outlined,
                        color: AppColors.coral,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              store.clinicDisplayName,
                              style: context.text.titleSmall,
                            ),
                            if (store.isDemo)
                              Text(clinicAddress, style: context.text.bodySmall)
                            else if (store.profile != null)
                              Text(
                                '${store.profile!.timezone} · ${store.profile!.role}',
                                style: context.text.bodySmall,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        SectionHeader(title: store.isDemo ? 'Demo' : 'Account'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                if (store.isDemo) ...[
                  ListTile(
                    leading: const TintedIcon(
                      icon: Icons.info_outline_rounded,
                      color: AppColors.violet,
                    ),
                    title:
                        Text('About this demo', style: context.text.titleSmall),
                    subtitle: Text(
                      'All patients, visits and payments are fictional. '
                      'Nothing is saved or sent anywhere.',
                      style: context.text.bodySmall,
                    ),
                  ),
                  const Divider(indent: 72),
                  ListTile(
                    onTap: () => _reset(context, store),
                    leading: const TintedIcon(
                      icon: Icons.restart_alt_rounded,
                      color: AppColors.amber,
                    ),
                    title:
                        Text('Reset demo data', style: context.text.titleSmall),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                  const Divider(indent: 72),
                ],
                ListTile(
                  onTap: () {
                    store.signOut();
                    Navigator.of(context).pushAndRemoveUntil(
                      fadeSlideRoute(const SignInScreen()),
                      (_) => false,
                    );
                  },
                  leading: const TintedIcon(
                    icon: Icons.logout_rounded,
                    color: AppColors.coral,
                  ),
                  title: Text('Sign out', style: context.text.titleSmall),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
