import 'package:material_ui/material_ui.dart';

import '../data/practice_backend.dart';
import '../models/appointment.dart';
import '../state/practice_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/avatars.dart';
import '../widgets/fade_slide_route.dart';
import '../widgets/motion.dart';
import '../widgets/pills.dart';
import '../widgets/section_header.dart';
import 'patient_profile_screen.dart';
import 'record_payment_sheet.dart';

class AppointmentDetailScreen extends StatefulWidget {
  const AppointmentDetailScreen({super.key, required this.appointmentId});

  final String appointmentId;

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  List<RecentVisit>? _recentVisits;
  bool _loadingDetail = false;
  String? _detailError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDetail());
  }

  Future<void> _loadDetail() async {
    final store = PracticeScope.read(context);
    if (store.isDemo) return;
    setState(() {
      _loadingDetail = true;
      _detailError = null;
    });
    try {
      final detail = await store.loadAppointmentDetail(widget.appointmentId);
      if (!mounted) return;
      setState(() {
        _recentVisits = detail?.recentVisits ?? const [];
        _loadingDetail = false;
      });
    } on PracticeApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _detailError = e.message;
        _loadingDetail = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = PracticeScope.of(context);
    final a = store.appointmentById(widget.appointmentId);
    final invoice = store.supportsBilling ? store.invoiceFor(a.id) : null;
    final demoPrevious = store
        .visitsOf(a.patient)
        .where(
          (v) =>
              v.id != a.id &&
              v.status == AppointmentStatus.completed &&
              v.dateTime.isBefore(a.dateTime),
        )
        .take(3)
        .toList();
    final apiVisits = _recentVisits;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        children: [
          _Header(appointment: a, isNew: store.isNewFor(a), store: store),
          FadeSlideIn(child: _StatusStepper(status: a.status)),
          if (_detailError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: AppCard(
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        color: AppColors.coral),
                    const SizedBox(width: 10),
                    Expanded(
                      child:
                          Text(_detailError!, style: context.text.bodySmall),
                    ),
                    TextButton(
                      onPressed: _loadDetail,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          FadeSlideIn(
            index: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AppCard(
                child: Column(
                  children: [
                    _InfoRow(
                      left: _Info(
                        Icons.medical_services_outlined,
                        'Service',
                        a.service.name,
                      ),
                      right: _Info(
                        Icons.event_rounded,
                        'Date',
                        relativeDayLabel(store.today, a.dateTime),
                      ),
                    ),
                    _InfoRow(
                      left: _Info(
                        Icons.schedule_rounded,
                        'Time',
                        '${formatClock(a.dateTime)} – ${formatClock(a.endTime)}',
                      ),
                      right: _Info(
                        Icons.timelapse_rounded,
                        'Duration',
                        a.service.durationLabel,
                      ),
                    ),
                    _InfoRow(
                      left: a.doctorName != null
                          ? _Info(
                              Icons.person_outline_rounded,
                              'Doctor',
                              a.doctorName!,
                            )
                          : _Info(
                              Icons.chair_alt_outlined,
                              'Chair',
                              'Chair ${a.chair}',
                            ),
                      right: _Info(
                        Icons.repeat_rounded,
                        'Visit type',
                        a.visitType.label,
                      ),
                    ),
                    _InfoRow(
                      left: _Info(
                        Icons.confirmation_number_outlined,
                        'Booking ID',
                        a.id,
                      ),
                      right: a.sittingLabel == null
                          ? null
                          : _Info(
                              Icons.stacked_line_chart_rounded,
                              'Treatment',
                              a.sittingLabel!,
                            ),
                      last: a.clinicName == null || a.clinicName!.isEmpty,
                    ),
                    if (a.clinicName != null && a.clinicName!.isNotEmpty)
                      _InfoRow(
                        left: _Info(
                          Icons.location_on_outlined,
                          'Branch',
                          a.clinicName!,
                        ),
                        last: true,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (a.concern != null || a.patient.alerts.isNotEmpty)
            FadeSlideIn(
              index: 2,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (a.concern != null) ...[
                        Text("Patient's concern",
                            style: context.text.bodySmall),
                        const SizedBox(height: 2),
                        Text(a.concern!, style: context.text.titleSmall),
                      ],
                      if (a.concern != null && a.patient.alerts.isNotEmpty)
                        const SizedBox(height: 12),
                      if (a.patient.alerts.isNotEmpty)
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final alert in a.patient.alerts)
                              TagPill(
                                label: alert,
                                color: AppColors.coral,
                                icon: Icons.warning_amber_rounded,
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          if (invoice != null)
            FadeSlideIn(
              index: 3,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: AppCard(
                  child: Row(
                    children: [
                      const TintedIcon(
                        icon: Icons.receipt_long_rounded,
                        color: AppColors.aqua,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${invoice.id} · ${formatInr(invoice.amount)}',
                              style: context.text.titleSmall,
                            ),
                            Text(
                              store.balanceOf(invoice) > 0
                                  ? 'Balance ${formatInr(store.balanceOf(invoice))}'
                                  : 'Paid in full',
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      TagPill(
                        label: store.statusOf(invoice).label,
                        color: invoiceColor(store.statusOf(invoice)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (!store.isDemo) ...[
            SectionHeader(
              title: 'Previous visits',
              trailing: apiVisits == null || apiVisits.isEmpty
                  ? null
                  : 'Last ${apiVisits.length}',
            ),
            if (_loadingDetail)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (apiVisits == null || apiVisits.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'First visit to the clinic.',
                  style: context.text.bodyMedium,
                ),
              )
            else
              for (final (i, v) in apiVisits.indexed)
                FadeSlideIn(
                  index: i + 4,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const TintedIcon(
                            icon: Icons.medical_services_outlined,
                            color: AppColors.primary,
                            size: 38,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(v.serviceName,
                                    style: context.text.titleSmall),
                                Text(
                                  '${v.doctorName} · ${v.status.label}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            formatDayMonth(v.dateTime),
                            style: context.text.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ] else ...[
            SectionHeader(
              title: 'Previous visits',
              trailing:
                  demoPrevious.isEmpty ? null : 'Last ${demoPrevious.length}',
            ),
            if (demoPrevious.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'First visit to the clinic.',
                  style: context.text.bodyMedium,
                ),
              ),
            for (final (i, v) in demoPrevious.indexed)
              FadeSlideIn(
                index: i + 4,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: AppCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        TintedIcon(
                          icon: v.service.icon,
                          color: v.service.category.color,
                          size: 38,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(v.service.name,
                                  style: context.text.titleSmall),
                              Text(
                                v.note ?? formatDate(v.dateTime),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          formatDayMonth(v.dateTime),
                          style: context.text.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
      bottomNavigationBar: _ActionBar(appointment: a, store: store),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.appointment,
    required this.isNew,
    required this.store,
  });

  final Appointment appointment;
  final bool isNew;
  final PracticeStore store;

  @override
  Widget build(BuildContext context) {
    final p = appointment.patient;
    return GradientHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GlassIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: 'Back',
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Appointment',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              HeaderPill(label: appointment.id),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              PatientAvatar(patient: p, size: 60, ring: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      [
                        if (p.ageLabel(store.today).isNotEmpty)
                          p.ageLabel(store.today),
                        p.gender,
                        p.maskedPhone,
                      ].join(' · '),
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12.5),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        HeaderPill(
                          label: isNew ? 'New patient' : 'Returning',
                          color: isNew ? AppColors.violet : AppColors.aqua,
                        ),
                        HeaderPill(label: appointment.status.label),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  radius: AppRadius.md,
                  onTap: () => Navigator.of(context).push(
                    fadeSlideRoute(PatientProfileScreen(patient: p)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.badge_outlined, color: Colors.white, size: 18),
                      SizedBox(width: 6),
                      Text(
                        'View profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GlassIconButton(
                icon: Icons.call_outlined,
                tooltip: 'Call patient',
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Calling ${p.firstName} (demo only)')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusStepper extends StatelessWidget {
  const _StatusStepper({required this.status});

  final AppointmentStatus status;

  static const _steps = [
    AppointmentStatus.scheduled,
    AppointmentStatus.checkedIn,
    AppointmentStatus.inChair,
    AppointmentStatus.completed,
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (!status.blocksSlot) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: AppCard(
          color: AppColors.coral.withValues(alpha: 0.1),
          shadow: const [],
          child: Row(
            children: [
              Icon(
                status == AppointmentStatus.noShow
                    ? Icons.person_off_outlined
                    : Icons.event_busy_rounded,
                color: AppColors.coral,
              ),
              const SizedBox(width: 10),
              Text(
                status == AppointmentStatus.noShow
                    ? 'Patient did not turn up'
                    : 'This appointment was cancelled',
                style: context.text.titleSmall,
              ),
            ],
          ),
        ),
      );
    }
    final current = _steps.indexOf(status);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: [
          for (final (i, step) in _steps.indexed) ...[
            if (i > 0)
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  height: 3,
                  margin: const EdgeInsets.only(bottom: 22),
                  decoration: BoxDecoration(
                    color: i <= current ? AppColors.primary : palette.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: i <= current ? AppColors.brandGradient : null,
                    color: i <= current ? null : palette.muted,
                  ),
                  child: Icon(
                    i < current
                        ? Icons.check_rounded
                        : [
                            Icons.event_rounded,
                            Icons.how_to_reg_rounded,
                            Icons.airline_seat_flat_angled_rounded,
                            Icons.task_alt_rounded,
                          ][i],
                    size: 16,
                    color: i <= current ? Colors.white : palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  step.label,
                  style: context.text.bodySmall?.copyWith(
                    fontSize: 10.5,
                    fontWeight:
                        i == current ? FontWeight.w700 : FontWeight.w500,
                    color: i == current ? palette.textPrimary : null,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Info {
  const _Info(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.left, this.right, this.last = false});

  final _Info left;
  final _Info? right;
  final bool last;

  @override
  Widget build(BuildContext context) {
    Widget cell(_Info info) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TintedIcon(icon: info.icon, color: AppColors.primary, size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(info.label, style: context.text.bodySmall),
                  Text(info.value, style: context.text.titleSmall),
                ],
              ),
            ),
          ],
        );
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: cell(left)),
          const SizedBox(width: 10),
          Expanded(child: right == null ? const SizedBox() : cell(right!)),
        ],
      ),
    );
  }
}

class _ActionBar extends StatefulWidget {
  const _ActionBar({required this.appointment, required this.store});

  final Appointment appointment;
  final PracticeStore store;

  @override
  State<_ActionBar> createState() => _ActionBarState();
}

class _ActionBarState extends State<_ActionBar> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on PracticeApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _complete(BuildContext context) async {
    final store = widget.store;
    final appointment = widget.appointment;
    if (!store.supportsBilling) {
      await _run(() async {
        await store.completeAsync(appointment.id);
        if (context.mounted) {
          await showSuccess(context, 'Visit completed');
        }
      });
      return;
    }
    final invoice = store.complete(appointment.id);
    await _collect(context, invoice.id, completing: true);
  }

  Future<void> _collect(
    BuildContext context,
    String invoiceId, {
    bool completing = false,
  }) async {
    final store = widget.store;
    final appointment = widget.appointment;
    final invoice = store.invoiceFor(appointment.id)!;
    final input = await showRecordPaymentSheet(
      context,
      invoice: invoice,
      balance: store.balanceOf(invoice),
    );
    if (!context.mounted) return;
    if (input == null) {
      if (completing) {
        await showSuccess(
          context,
          'Visit completed',
          detail: '${invoice.id} added to pending dues',
        );
      }
      return;
    }
    store.recordPayment(invoice, input.amount, input.method);
    await showSuccess(
      context,
      completing ? 'Visit completed' : 'Payment recorded',
      detail: '${formatInr(input.amount)} received via ${input.method.label}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final a = widget.appointment;
    final invoice = store.supportsBilling ? store.invoiceFor(a.id) : null;
    final canNoShow = a.status == AppointmentStatus.scheduled ||
        a.status == AppointmentStatus.checkedIn;
    final (String label, IconData icon, VoidCallback onPressed)? primary =
        switch (a.status) {
      AppointmentStatus.scheduled => (
          'Check in',
          Icons.how_to_reg_rounded,
          () => _run(() => store.checkInAsync(a.id)),
        ),
      AppointmentStatus.checkedIn => (
          'Start visit',
          Icons.play_arrow_rounded,
          () => _run(() => store.startVisitAsync(a.id)),
        ),
      AppointmentStatus.inChair => (
          'Complete visit',
          Icons.task_alt_rounded,
          () => _complete(context),
        ),
      AppointmentStatus.completed
          when invoice != null && store.balanceOf(invoice) > 0 =>
        (
          'Record payment',
          Icons.payments_outlined,
          () => _collect(context, invoice.id),
        ),
      _ => null,
    };
    if (primary == null) {
      return const SizedBox.shrink();
    }
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              if (canNoShow) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => _run(() => store.markNoShowAsync(a.id)),
                    child: const Text('Mark no-show'),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _busy ? null : primary.$3,
                  icon: Icon(primary.$2),
                  label: Text(primary.$1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
