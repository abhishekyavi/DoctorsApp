import 'package:material_ui/material_ui.dart';

import '../models/appointment.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'app_card.dart';
import 'avatars.dart';
import 'pills.dart';

/// One appointment on the day's vertical timeline.
///
/// Swipe right to check in, left to mark a no-show.
class TimelineTile extends StatelessWidget {
  const TimelineTile({
    super.key,
    required this.appointment,
    required this.isNew,
    required this.onTap,
    this.isLast = false,
    this.onCheckIn,
    this.onNoShow,
  });

  final Appointment appointment;
  final bool isNew;
  final bool isLast;
  final VoidCallback onTap;
  final VoidCallback? onCheckIn;
  final VoidCallback? onNoShow;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final a = appointment;
    final color = statusColor(a.status);
    final current = a.status == AppointmentStatus.inChair;
    final faded = a.status == AppointmentStatus.cancelled ||
        a.status == AppointmentStatus.noShow;

    Widget card = AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      border: current
          ? Border.all(color: AppColors.amber, width: 1.6)
          : (palette.isDark ? Border.all(color: palette.border) : null),
      shadow: current
          ? [
              BoxShadow(
                color: AppColors.amber.withValues(alpha: 0.35),
                blurRadius: 22,
                offset: const Offset(0, 6),
              ),
            ]
          : null,
      child: Opacity(
        opacity: faded ? 0.55 : 1,
        child: Row(
          children: [
            PatientAvatar(patient: a.patient, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    a.patient.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(
                      decoration: faded ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    a.sittingLabel == null
                        ? a.service.name
                        : '${a.service.name} · ${a.sittingLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      StatusChip(status: a.status, dense: true),
                      PatientTypeBadge(isNew: isNew),
                      if (a.clinicName != null && a.clinicName!.isNotEmpty)
                        TagPill(
                          label: a.clinicName!,
                          color: AppColors.primary,
                          icon: Icons.location_on_outlined,
                          dense: true,
                        ),
                      if (a.patient.alerts.isNotEmpty)
                        const TagPill(
                          label: 'Alert',
                          color: AppColors.coral,
                          icon: Icons.warning_amber_rounded,
                          dense: true,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: palette.textSecondary),
          ],
        ),
      ),
    );

    if (onCheckIn != null || onNoShow != null) {
      card = Dismissible(
        key: ValueKey('swipe-${a.id}'),
        direction: onCheckIn != null && onNoShow != null
            ? DismissDirection.horizontal
            : onCheckIn != null
                ? DismissDirection.startToEnd
                : DismissDirection.endToStart,
        background: const _SwipeAction(
          label: 'Check in',
          icon: Icons.how_to_reg_rounded,
          color: AppColors.violet,
          alignment: Alignment.centerLeft,
        ),
        secondaryBackground: const _SwipeAction(
          label: 'No-show',
          icon: Icons.person_off_outlined,
          color: AppColors.coral,
          alignment: Alignment.centerRight,
        ),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            onCheckIn?.call();
          } else {
            onNoShow?.call();
          }
          return false;
        },
        child: card,
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 62,
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatClock(a.dateTime),
                    style: context.text.labelLarge?.copyWith(
                      fontSize: 12.5,
                      color: current ? AppColors.amber : palette.textPrimary,
                    ),
                  ),
                  Text(
                    _compactDuration(a.service.durationMinutes),
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 22,
            child: Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    border: Border.all(color: palette.canvas, width: 2),
                    boxShadow: current
                        ? [
                            BoxShadow(
                              color: color.withValues(alpha: 0.6),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: palette.border),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: card,
            ),
          ),
        ],
      ),
    );
  }
}

class _SwipeAction extends StatelessWidget {
  const _SwipeAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.alignment,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// A red "now" marker between timeline tiles.
class NowIndicator extends StatelessWidget {
  const NowIndicator({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            child: Text(
              'Now\n${formatClock(now)}',
              style: const TextStyle(
                color: AppColors.coral,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: AppColors.coral,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.coral.withValues(alpha: 0.6),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.coral,
                    AppColors.coral.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _compactDuration(int minutes) {
  if (minutes < 60) return '$minutes min';
  final rest = minutes % 60;
  return rest == 0 ? '${minutes ~/ 60} hr' : '${minutes ~/ 60}h ${rest}m';
}
