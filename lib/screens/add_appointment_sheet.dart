import 'package:material_ui/material_ui.dart';

import '../data/demo_data.dart';
import '../models/dental_service.dart';
import '../models/patient.dart';
import '../state/practice_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Quick booking for a walk-in or a phone call.
Future<void> showAddAppointmentSheet(
  BuildContext context, {
  DateTime? day,
  TimeOfDay? slot,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _AddAppointmentSheet(initialDay: day, initialSlot: slot),
  );
}

class _AddAppointmentSheet extends StatefulWidget {
  const _AddAppointmentSheet({this.initialDay, this.initialSlot});

  final DateTime? initialDay;
  final TimeOfDay? initialSlot;

  @override
  State<_AddAppointmentSheet> createState() => _AddAppointmentSheetState();
}

class _AddAppointmentSheetState extends State<_AddAppointmentSheet> {
  Patient? _patient;
  DentalService _service = dentalServices.first;
  late DateTime _day;
  TimeOfDay? _slot;
  late List<DateTime> _days;

  @override
  void initState() {
    super.initState();
    final store = PracticeScope.read(context);
    _days = [
      for (var i = 0; i < 14; i++)
        if (store.isOpen(addDays(store.today, i))) addDays(store.today, i),
    ].take(10).toList();
    _day = widget.initialDay ??
        _days.firstWhere(
          (d) => store.freeSlotsFor(d, _service).isNotEmpty,
          orElse: () => _days.first,
        );
    if (!_days.any((d) => isSameDay(d, _day))) {
      _days = [_day, ..._days];
    }
    _slot = widget.initialSlot;
  }

  @override
  Widget build(BuildContext context) {
    final store = PracticeScope.of(context);
    final palette = context.palette;
    final slots = store.freeSlotsFor(_day, _service);
    if (_slot != null && !slots.contains(_slot)) {
      _slot = null;
    }
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('New appointment', style: context.text.titleLarge),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<Patient>(
                initialValue: _patient,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Patient',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                items: [
                  for (final p in store.patients)
                    DropdownMenuItem(value: p, child: Text(p.name)),
                ],
                onChanged: (p) => setState(() => _patient = p),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<DentalService>(
                initialValue: _service,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Service',
                  prefixIcon: Icon(Icons.medical_services_outlined),
                ),
                items: [
                  for (final s in dentalServices)
                    DropdownMenuItem(
                      value: s,
                      child: Text(
                        '${s.name} · ${s.durationLabel}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (s) => setState(() => _service = s ?? _service),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Day', style: context.text.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 64,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _days.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final d = _days[i];
                    final selected = isSameDay(d, _day);
                    return GestureDetector(
                      onTap: () => setState(() => _day = d),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 54,
                        decoration: BoxDecoration(
                          gradient: selected ? AppColors.brandGradient : null,
                          color: selected ? null : palette.muted,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              weekdayShort(d),
                              style: TextStyle(
                                fontSize: 11,
                                color: selected
                                    ? Colors.white70
                                    : palette.textSecondary,
                              ),
                            ),
                            Text(
                              '${d.day}',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : palette.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Time', style: context.text.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              if (slots.isEmpty)
                Text('No free slots on this day.',
                    style: context.text.bodySmall)
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in slots)
                      ChoiceChip(
                        label: Text(formatClock(atTime(_day, s))),
                        selected: s == _slot,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color:
                              s == _slot ? Colors.white : palette.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                        onSelected: (_) => setState(() => _slot = s),
                      ),
                  ],
                ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton.icon(
                onPressed: _patient == null || _slot == null
                    ? null
                    : () {
                        final a = store.addAppointment(
                          patient: _patient!,
                          service: _service,
                          day: _day,
                          slot: _slot!,
                        );
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Booked ${a.patient.firstName} for '
                              '${formatDayMonth(a.dateTime)}, '
                              '${formatClock(a.dateTime)}',
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.event_available_rounded),
                label: const Text('Book appointment'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
