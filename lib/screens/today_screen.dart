import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/practice_backend.dart';
import '../models/appointment.dart';
import '../state/practice_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/avatars.dart';
import '../widgets/charts.dart';
import '../widgets/fade_slide_route.dart';
import '../widgets/kpi_card.dart';
import '../widgets/motion.dart';
import '../widgets/pills.dart';
import '../widgets/section_header.dart';
import '../widgets/timeline_tile.dart';
import 'appointment_detail_screen.dart';

String greetingFor(DateTime now) => now.hour < 12
    ? 'Good morning,'
    : now.hour < 17
        ? 'Good afternoon,'
        : 'Good evening,';

void openAppointment(BuildContext context, Appointment appointment) {
  Navigator.of(context).push(
    fadeSlideRoute(AppointmentDetailScreen(appointmentId: appointment.id)),
  );
}

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.onOpenSchedule});

  final VoidCallback onOpenSchedule;

  @override
  Widget build(BuildContext context) {
    final store = PracticeScope.of(context);
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: store.refresh,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.navBarClearance),
        children: [
          _Header(store: store),
          if (store.isLoading && store.appointments.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (store.error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: AppCard(
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        color: AppColors.coral),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(store.error!, style: context.text.bodySmall),
                    ),
                    TextButton(
                      onPressed: store.refresh,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          SkeletonGate(
            tab: 'today',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _KpiRow(store: store),
                SectionHeader(
                  title: "Today's schedule",
                  trailing: 'View week',
                  onTrailingTap: onOpenSchedule,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                ),
                _Timeline(store: store),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.store});

  final PracticeStore store;

  @override
  Widget build(BuildContext context) {
    final current = store.currentAppointment;
    return GradientHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InitialsAvatar(
                initials: initialsOf(store.doctorDisplayName),
                color: AppColors.primary,
                size: 44,
                ring: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greetingFor(store.now),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      store.doctorGreetingName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              if (!store.isDemo) ...[
                GlassIconButton(
                  icon: Icons.refresh_rounded,
                  tooltip: 'Refresh appointments',
                  onPressed: store.refresh,
                ),
                const SizedBox(width: 8),
              ],
              GlassIconButton(
                icon: Icons.notifications_none_rounded,
                tooltip: 'Notifications',
                badge: true,
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('2 lab reports ready (demo only)'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              HeaderPill(
                icon: Icons.calendar_today_rounded,
                label: formatDate(store.today),
              ),
              if (current != null)
                HeaderPill(
                  icon: Icons.airline_seat_flat_angled_rounded,
                  label: 'In chair: ${current.patient.firstName}',
                  color: AppColors.amber,
                ),
            ],
          ),
          const SizedBox(height: 16),
          _NextPatientCard(store: store),
        ],
      ),
    );
  }
}

class _NextPatientCard extends StatelessWidget {
  const _NextPatientCard({required this.store});

  final PracticeStore store;

  @override
  Widget build(BuildContext context) {
    final next = store.nextPatient;
    if (next == null) {
      final upcoming = store.nextUpcoming;
      return GlassCard(
        child: Row(
          children: [
            const Icon(Icons.celebration_outlined,
                color: Colors.white, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.isOpen(store.today)
                        ? 'No more patients today'
                        : 'Clinic closed today',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  if (upcoming != null)
                    Text(
                      'Next: ${upcoming.patient.name}, '
                      '${relativeDayLabel(store.today, upcoming.dateTime)} '
                      '${formatClock(upcoming.dateTime)}',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12.5),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    final isNew = store.isNewFor(next);
    return GlassCard(
      onTap: () => openAppointment(context, next),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'NEXT PATIENT',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              _Countdown(start: next.dateTime, clock: store.clock),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              PatientAvatar(patient: next.patient, size: 54),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      next.patient.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      next.service.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                    Text(
                      '${formatClock(next.dateTime)} · ${next.service.durationLabel}'
                      ' · Chair ${next.chair}',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              HeaderPill(
                label: isNew ? 'New patient' : 'Returning',
                icon: isNew ? Icons.fiber_new_rounded : Icons.replay_rounded,
                color: isNew ? AppColors.violet : AppColors.aqua,
              ),
              HeaderPill(label: next.status.label),
              for (final alert in next.patient.alerts)
                HeaderPill(
                  label: alert,
                  icon: Icons.warning_amber_rounded,
                  color: AppColors.coral,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "in 25 min", refreshed every 30 seconds.
class _Countdown extends StatefulWidget {
  const _Countdown({required this.start, required this.clock});

  final DateTime start;
  final DateTime Function() clock;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  late final Timer _timer =
      Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.aqua,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.schedule_rounded, size: 13, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            countdownLabel(widget.clock(), widget.start),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiRow extends StatelessWidget {
  const _KpiRow({required this.store});

  final PracticeStore store;

  @override
  Widget build(BuildContext context) {
    final total = store.todaysCount;
    final done = store.todaysDoneCount;
    final week = store.last7Days;
    final cards = [
      KpiCard(
        icon: Icons.event_available_rounded,
        color: AppColors.primary,
        label: "Today's appointments",
        value: total,
        format: (v) => '$v',
        caption: '$done done · ${total - done} to go',
        trailing: ProgressRing(
          progress: total == 0 ? 0 : done / total,
          size: 34,
          stroke: 4,
          color: AppColors.primary,
        ),
        footer: Sparkline(
          values: [
            for (var i = 6; i >= 0; i--)
              store.bookedCountOn(addDays(store.today, -i)),
          ],
          color: AppColors.primary,
        ),
      ),
      KpiCard(
        icon: Icons.person_add_alt_1_rounded,
        color: AppColors.violet,
        label: 'New vs returning',
        value: store.newTodayCount,
        format: (v) => '$v new',
        caption: '${store.returningTodayCount} returning',
        footer: _SplitBar(
          first: store.newTodayCount,
          second: store.returningTodayCount,
        ),
      ),
      if (store.supportsBilling)
        KpiCard(
          icon: Icons.account_balance_wallet_rounded,
          color: AppColors.aqua,
          label: 'Collected today',
          value: store.collectedToday,
          format: formatInr,
          caption: '${formatInrCompact(store.collectedThisWeek)} this week',
          footer: Sparkline(
            values: [for (final d in week) d.amount],
            color: AppColors.aqua,
          ),
        ),
      if (store.supportsBilling)
        KpiCard(
          icon: Icons.pending_actions_rounded,
          color: AppColors.coral,
          label: 'Pending dues',
          value: store.pendingDues,
          format: formatInr,
          caption: '${store.outstandingInvoices.length} invoices open',
          footer: _SplitBar(
            first: store.pendingDues,
            second: store.collectedThisMonth,
            firstColor: AppColors.coral,
            secondColor: AppColors.aqua,
          ),
        ),
    ];
    return SizedBox(
      height: 206,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: cards.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) => FadeSlideIn(index: i, child: cards[i]),
      ),
    );
  }
}

class _SplitBar extends StatelessWidget {
  const _SplitBar({
    required this.first,
    required this.second,
    this.firstColor = AppColors.violet,
    this.secondColor = AppColors.aqua,
  });

  final int first;
  final int second;
  final Color firstColor;
  final Color secondColor;

  @override
  Widget build(BuildContext context) {
    final total = first + second;
    return SizedBox(
      height: 28,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: SizedBox(
            height: 8,
            child: total == 0
                ? ColoredBox(color: context.palette.muted)
                : Row(
                    children: [
                      if (first > 0)
                        Expanded(
                            flex: first, child: ColoredBox(color: firstColor)),
                      if (first > 0 && second > 0) const SizedBox(width: 3),
                      if (second > 0)
                        Expanded(
                          flex: second,
                          child: ColoredBox(color: secondColor),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.store});

  final PracticeStore store;

  @override
  Widget build(BuildContext context) {
    final list = store.todaysAppointments;
    if (list.isEmpty) {
      return EmptyState(
        icon: store.isOpen(store.today)
            ? Icons.event_busy_rounded
            : Icons.weekend_outlined,
        title: store.isOpen(store.today)
            ? 'No appointments today'
            : 'Clinic closed on Sundays',
        message: 'Enjoy the break. Upcoming visits are on the Schedule tab.',
      );
    }
    final now = store.now;
    final nowIndex = list.indexWhere((a) => a.dateTime.isAfter(now));
    final children = <Widget>[];
    for (final (i, a) in list.indexed) {
      if (i == nowIndex) {
        children.add(NowIndicator(now: now));
      }
      final open = a.status == AppointmentStatus.scheduled ||
          a.status == AppointmentStatus.checkedIn;
      children.add(
        FadeSlideIn(
          index: i,
          child: TimelineTile(
            appointment: a,
            isNew: store.isNewFor(a),
            isLast: i == list.length - 1,
            onTap: () => openAppointment(context, a),
            onCheckIn: a.status == AppointmentStatus.scheduled
                ? () async {
                    try {
                      await store.checkInAsync(a.id);
                      if (context.mounted) {
                        _toast(context, '${a.patient.firstName} checked in');
                      }
                    } on PracticeApiException catch (e) {
                      if (context.mounted) _toast(context, e.message);
                    }
                  }
                : null,
            onNoShow: open
                ? () async {
                    try {
                      await store.markNoShowAsync(a.id);
                      if (context.mounted) {
                        _toast(
                            context, '${a.patient.firstName} marked as no-show');
                      }
                    } on PracticeApiException catch (e) {
                      if (context.mounted) _toast(context, e.message);
                    }
                  }
                : null,
          ),
        ),
      );
    }
    if (nowIndex == -1) {
      children.add(NowIndicator(now: now));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(children: children),
    );
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
