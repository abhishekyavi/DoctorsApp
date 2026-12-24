import 'package:material_ui/material_ui.dart';

import '../models/appointment.dart';
import '../models/payment.dart';
import '../theme/app_theme.dart';

Color statusColor(AppointmentStatus status) => switch (status) {
      AppointmentStatus.scheduled => AppColors.primary,
      AppointmentStatus.checkedIn => AppColors.violet,
      AppointmentStatus.inChair => AppColors.amber,
      AppointmentStatus.completed => AppColors.aqua,
      AppointmentStatus.noShow => AppColors.coral,
      AppointmentStatus.cancelled => AppColors.grey,
    };

Color invoiceColor(InvoiceStatus status) => switch (status) {
      InvoiceStatus.paid => AppColors.aqua,
      InvoiceStatus.partial => AppColors.amber,
      InvoiceStatus.due => AppColors.coral,
    };

/// A small tinted pill label.
class TagPill extends StatelessWidget {
  const TagPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.dense = false,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final dark = context.palette.isDark;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: dark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 11 : 13, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: dark ? Color.lerp(color, Colors.white, 0.25) : color,
                fontSize: dense ? 10.5 : 11.5,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.dense = false});

  final AppointmentStatus status;
  final bool dense;

  @override
  Widget build(BuildContext context) =>
      TagPill(label: status.label, color: statusColor(status), dense: dense);
}

/// "New" (violet) or "Returning" (aqua).
class PatientTypeBadge extends StatelessWidget {
  const PatientTypeBadge({super.key, required this.isNew, this.dense = true});

  final bool isNew;
  final bool dense;

  @override
  Widget build(BuildContext context) => TagPill(
        label: isNew ? 'New' : 'Returning',
        color: isNew ? AppColors.violet : AppColors.aqua,
        icon: isNew ? Icons.fiber_new_rounded : Icons.replay_rounded,
        dense: dense,
      );
}

/// White-on-glass pill for use inside gradient headers.
class HeaderPill extends StatelessWidget {
  const HeaderPill({super.key, required this.label, this.icon, this.color});

  final String label;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (color ?? Colors.white).withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: Colors.white),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
