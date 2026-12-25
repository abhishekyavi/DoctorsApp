import 'package:material_ui/material_ui.dart';

import '../data/demo_data.dart';
import '../data/demo_generator.dart';
import '../models/appointment.dart';
import '../state/practice_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/avatars.dart';
import '../widgets/motion.dart';
import '../widgets/pills.dart';
import 'add_appointment_sheet.dart';
import 'today_screen.dart';

enum _View { day, week }

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  _View _view = _View.day;
  DateTime? _selected;

  /// Clinic branch to show, or null for all branches.
  String? _branch;

  void _selectDay(PracticeStore store, DateTime day, {bool openDay = false}) {
    final week = store.weekOf(day);
    store.ensureRangeLoaded(week.first, week.last);
    setState(() {
      _selected = day;
      if (openDay) _view = _View.day;
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = PracticeScope.of(context);
    final selected = _selected ?? store.today;
    final week = store.weekOf(selected);
    final branches = store.branchNames;
    // Drop a stale filter if that branch no longer has loaded appointments.
    final branch = branches.contains(_branch) ? _branch : null;
    final showBranchFilter = branches.length > 1;
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: store.refresh,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.navBarClearance),
        children: [
          GradientHeader(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Schedule',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            monthYear(selected),
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    if (!store.isDemo) ...[
                      GlassIconButton(
                        icon: Icons.refresh_rounded,
                        tooltip: 'Refresh schedule',
                        onPressed: store.refresh,
                      ),
                      const SizedBox(width: 8),
                    ],
                    _ViewToggle(
                      view: _view,
                      onChanged: (v) => setState(() => _view = v),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _WeekArrow(
                      icon: Icons.chevron_left_rounded,
                      tooltip: 'Previous week',
                      onTap: () => _selectDay(store, addDays(selected, -7)),
                    ),
                    for (final day in week)
                      Expanded(
                        child: _DayTile(
                          day: day,
                          selected: isSameDay(day, selected),
                          isToday: isSameDay(day, store.today),
                          count: _bookedOn(store, day, branch).length,
                          closed: !store.isOpen(day) &&
                              _bookedOn(store, day, branch).isEmpty,
                          onTap: () => _selectDay(store, day, openDay: true),
                        ),
                      ),
                    _WeekArrow(
                      icon: Icons.chevron_right_rounded,
                      tooltip: 'Next week',
                      onTap: () => _selectDay(store, addDays(selected, 7)),
                    ),
                  ],
                ),
                if (showBranchFilter) ...[
                  const SizedBox(height: 14),
                  _BranchFilter(
                    branches: branches,
                    selected: branch,
                    onChanged: (b) => setState(() => _branch = b),
                  ),
                ],
              ],
            ),
          ),
          SkeletonGate(
            tab: 'schedule',
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _view == _View.day
                  ? _DayView(
                      key: ValueKey('d$selected$branch'),
                      day: selected,
                      store: store,
                      branch: branch,
                      showBranch: branches.isNotEmpty,
                    )
                  : _WeekView(
                      key: ValueKey('w$selected$branch'),
                      week: week,
                      store: store,
                      branch: branch,
                      onOpenDay: (d) => _selectDay(store, d, openDay: true),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Active appointments on [day], optionally restricted to one [branch].
List<Appointment> _bookedOn(PracticeStore store, DateTime day, String? branch) {
  return [
    for (final a in store.appointmentsOn(day))
      if (a.status.blocksSlot && (branch == null || a.clinicName == branch)) a,
  ];
}

class _BranchFilter extends StatelessWidget {
  const _BranchFilter({
    required this.branches,
    required this.selected,
    required this.onChanged,
  });

  final List<String> branches;
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _BranchChip(
            label: 'All branches',
            selected: selected == null,
            onTap: () => onChanged(null),
          ),
          for (final b in branches) ...[
            const SizedBox(width: 8),
            _BranchChip(
              label: b,
              selected: selected == b,
              onTap: () => onChanged(b),
            ),
          ],
        ],
      ),
    );
  }
}

class _BranchChip extends StatelessWidget {
  const _BranchChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? Colors.white
                : Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 14,
                color: selected ? AppColors.navy : Colors.white,
              ),
              const SizedBox(width: 4),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? AppColors.navy : Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewToggle extends StatelessWidget {
  const _ViewToggle({required this.view, required this.onChanged});

  final _View view;
  final ValueChanged<_View> onChanged;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(4),
      radius: 99,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final v in _View.values)
            Semantics(
              button: true,
              selected: v == view,
              child: GestureDetector(
                onTap: () => onChanged(v),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: v == view ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    v == _View.day ? 'Day' : 'Week',
                    style: TextStyle(
                      color: v == view ? AppColors.navy : Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekArrow extends StatelessWidget {
  const _WeekArrow({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 20,
        child: Icon(icon, color: Colors.white70, size: 22),
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.count,
    required this.closed,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool isToday;
  final int count;
  final bool closed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.navy : Colors.white;
    return Semantics(
      button: true,
      selected: selected,
      label: '${formatDate(day)}, ${closed ? 'closed' : '$count bookings'}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? Colors.white
                : Colors.white.withValues(alpha: isToday ? 0.16 : 0),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                weekdayShort(day).substring(0, 1),
                style: TextStyle(
                  color: fg.withValues(alpha: 0.7),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${day.day}',
                style: TextStyle(
                  color: fg,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                height: 16,
                constraints: const BoxConstraints(minWidth: 16),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: closed
                      ? Colors.transparent
                      : selected
                          ? AppColors.primary
                          : Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  closed ? '–' : '$count',
                  style: TextStyle(
                    color: closed ? fg.withValues(alpha: 0.6) : Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayView extends StatelessWidget {
  const _DayView({
    super.key,
    required this.day,
    required this.store,
    this.branch,
    this.showBranch = false,
  });

  final DateTime day;
  final PracticeStore store;

  /// Only show appointments at this clinic branch; null shows all.
  final String? branch;

  /// Whether to label each appointment card with its branch.
  final bool showBranch;

  @override
  Widget build(BuildContext context) {
    final booked = _bookedOn(store, day, branch);
    if (!store.isOpen(day) && booked.isEmpty) {
      return const EmptyState(
        icon: Icons.weekend_outlined,
        title: 'Clinic closed on Sundays',
        message: 'No appointments can be booked on this day.',
      );
    }
    final slots = slotsForDay(day);
    // Real bookings may start outside the standard grid (e.g. 4:00 PM or a
    // Saturday evening), so add a row for every start time the grid lacks.
    final rowTimes = <TimeOfDay>{
      ...slots,
      for (final a in booked) TimeOfDay.fromDateTime(a.dateTime),
    }.toList()
      ..sort(_compareTimes);
    final free = slots.where((s) => store.isSlotFree(day, s)).length;
    final expected = booked.fold(0, (sum, a) => sum + a.service.price);
    final children = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                relativeDayLabel(store.today, day) == formatDate(day)
                    ? formatDate(day)
                    : '${relativeDayLabel(store.today, day)}, ${formatDayMonth(day)}',
                style: context.text.titleMedium?.copyWith(fontSize: 17),
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
        child: Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            TagPill(
              label: '${booked.length} booked',
              color: AppColors.primary,
              icon: Icons.event_available_rounded,
            ),
            TagPill(
              label: '$free free slots',
              color: AppColors.aqua,
              icon: Icons.event_seat_outlined,
            ),
            if (store.supportsBilling)
              TagPill(
                label: '${formatInr(expected)} expected',
                color: AppColors.violet,
                icon: Icons.currency_rupee_rounded,
              ),
          ],
        ),
      ),
    ];
    var index = 0;
    for (final (gi, group) in slotGroups.indexed) {
      final groupTimes = [
        for (final t in rowTimes)
          if (_groupIndexFor(t) == gi) t,
      ];
      if (groupTimes.isEmpty) continue;
      children.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            children: [
              Icon(group.icon, size: 18, color: AppColors.amber),
              const SizedBox(width: 6),
              Text(group.label, style: context.text.titleSmall),
            ],
          ),
        ),
      );
      for (final time in groupTimes) {
        final start = atTime(day, time);
        children.add(
          FadeSlideIn(
            index: index++,
            child: _SlotRow(
              day: day,
              slot: time,
              store: store,
              isGridSlot: slots.contains(time),
              starting: [
                for (final a in booked)
                  if (a.dateTime == start) a,
              ],
              continuing: [
                for (final a in booked)
                  if (a.dateTime.isBefore(start) && a.endTime.isAfter(start))
                    a,
              ],
              showBranch: showBranch,
            ),
          ),
        );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

int _compareTimes(TimeOfDay a, TimeOfDay b) =>
    (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute);

/// Index of the [slotGroups] entry (Morning/Afternoon/Evening) a time
/// belongs to: the last group whose first slot is not after [t].
int _groupIndexFor(TimeOfDay t) {
  var result = 0;
  for (final (i, group) in slotGroups.indexed) {
    if (_compareTimes(group.slots.first, t) <= 0) result = i;
  }
  return result;
}

class _SlotRow extends StatelessWidget {
  const _SlotRow({
    required this.day,
    required this.slot,
    required this.store,
    required this.isGridSlot,
    required this.starting,
    required this.continuing,
    this.showBranch = false,
  });

  final DateTime day;
  final TimeOfDay slot;
  final PracticeStore store;

  /// False for rows added only because an appointment starts at this time.
  final bool isGridSlot;

  /// Appointments starting exactly at [slot]; several when the doctor is
  /// booked at the same time in different branches.
  final List<Appointment> starting;

  /// Appointments that started earlier and are still running at [slot].
  final List<Appointment> continuing;

  final bool showBranch;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final start = atTime(day, slot);
    final isStart = starting.isNotEmpty;
    final past = !start.isAfter(store.now);

    Widget body;
    if (starting.isEmpty && continuing.isEmpty) {
      final canBook = !past && store.supportsBooking && isGridSlot;
      body = GestureDetector(
        onTap: !canBook
            ? null
            : () => showAddAppointmentSheet(context, day: day, slot: slot),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              Text(
                past ? 'Free' : 'Free slot',
                style: context.text.bodySmall,
              ),
              const Spacer(),
              if (canBook)
                const Icon(
                  Icons.add_circle_outline_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
            ],
          ),
        ),
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, a) in starting.indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
              child: _AppointmentCard(appointment: a, showBranch: showBranch),
            ),
          for (final a in continuing)
            Container(
              height: 28,
              margin: EdgeInsets.only(left: 18, top: isStart ? 4 : 0),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: statusColor(a.status).withValues(alpha: 0.5),
                    width: 3,
                  ),
                ),
              ),
              padding: const EdgeInsets.only(left: 10),
              alignment: Alignment.centerLeft,
              child: Text(
                '${a.patient.firstName} continues',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall,
              ),
            ),
        ],
      );
    }
    final emptyRow = starting.isEmpty && continuing.isEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: Padding(
              padding: EdgeInsets.only(top: emptyRow || isStart ? 12 : 4),
              child: Text(
                formatClock(start),
                style: context.text.bodySmall?.copyWith(
                  fontWeight: isStart ? FontWeight.w700 : FontWeight.w500,
                  color: isStart ? palette.textPrimary : null,
                ),
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.appointment, this.showBranch = false});

  final Appointment appointment;
  final bool showBranch;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final branch = a.clinicName;
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => openAppointment(context, a),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: statusColor(a.status),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 10),
          PatientAvatar(patient: a.patient, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.patient.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  '${a.service.name} · ${a.service.durationLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall,
                ),
                if (showBranch && branch != null && branch.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: TagPill(
                      label: branch,
                      color: AppColors.primary,
                      icon: Icons.location_on_outlined,
                      dense: true,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          StatusChip(status: a.status, dense: true),
        ],
      ),
    );
  }
}

class _WeekView extends StatelessWidget {
  const _WeekView({
    super.key,
    required this.week,
    required this.store,
    required this.onOpenDay,
    this.branch,
  });

  final List<DateTime> week;
  final PracticeStore store;
  final ValueChanged<DateTime> onOpenDay;
  final String? branch;

  @override
  Widget build(BuildContext context) {
    final total = week.fold(
      0,
      (sum, d) => sum + _bookedOn(store, d, branch).length,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Text(
            '$total appointments this week',
            style: context.text.titleMedium?.copyWith(fontSize: 17),
          ),
        ),
        for (final (i, day) in week.indexed)
          FadeSlideIn(
            index: i,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: _WeekDayCard(
                day: day,
                store: store,
                branch: branch,
                onOpen: onOpenDay,
              ),
            ),
          ),
      ],
    );
  }
}

class _WeekDayCard extends StatelessWidget {
  const _WeekDayCard({
    required this.day,
    required this.store,
    required this.onOpen,
    this.branch,
  });

  final DateTime day;
  final PracticeStore store;
  final ValueChanged<DateTime> onOpen;
  final String? branch;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final list = _bookedOn(store, day, branch);
    final isToday = isSameDay(day, store.today);
    final closed = !store.isOpen(day) && list.isEmpty;
    final expected = list.fold(0, (sum, a) => sum + a.service.price);
    return AppCard(
      onTap: closed ? null : () => onOpen(day),
      border: isToday ? Border.all(color: AppColors.primary, width: 1.4) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${weekdayShort(day)}, ${formatDayMonth(day)}',
                style: context.text.titleSmall,
              ),
              if (isToday) ...[
                const SizedBox(width: 8),
                const TagPill(
                    label: 'Today', color: AppColors.primary, dense: true),
              ],
              const Spacer(),
              Text(
                closed
                    ? 'Closed'
                    : store.supportsBilling
                        ? '${list.length} · ${formatInrCompact(expected)}'
                        : '${list.length} booked',
                style: context.text.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (!closed && list.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('No bookings yet', style: context.text.bodySmall),
            ),
          for (final a in list.take(4))
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: statusColor(a.status),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 68,
                    child: Text(
                      formatClock(a.dateTime),
                      style: context.text.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${a.patient.name} · ${a.service.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          if (list.length > 4)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '+${list.length - 4} more',
                style: context.text.bodySmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
