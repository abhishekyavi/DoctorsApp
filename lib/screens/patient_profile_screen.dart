import 'package:material_ui/material_ui.dart';

import '../models/appointment.dart';
import '../models/patient.dart';
import '../state/practice_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/avatars.dart';
import '../widgets/charts.dart';
import '../widgets/motion.dart';
import '../widgets/pills.dart';
import '../widgets/section_header.dart';
import 'today_screen.dart';

class PatientProfileScreen extends StatefulWidget {
  const PatientProfileScreen({super.key, required this.patient});

  final Patient patient;

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  final _scroll = ScrollController();
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final collapsed = _scroll.offset > 220;
      if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _demo(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$message (demo only)')));
  }

  @override
  Widget build(BuildContext context) {
    final store = PracticeScope.of(context);
    final palette = context.palette;
    final p = widget.patient;
    final isNew = store.isNewPatient(p);
    final topPadding = MediaQuery.paddingOf(context).top;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        body: NestedScrollView(
          controller: _scroll,
          headerSliverBuilder: (context, _) => [
            SliverAppBar(
              pinned: true,
              expandedHeight: 340 + topPadding,
              backgroundColor: AppColors.navy,
              foregroundColor: Colors.white,
              title: AnimatedOpacity(
                opacity: _collapsed ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: Text(p.name, style: const TextStyle(fontSize: 17)),
              ),
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: GradientHeader(
                  padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
                  child: Column(
                    children: [
                      PatientAvatar(
                          patient: p, size: 76, hero: true, ring: true),
                      const SizedBox(height: 10),
                      Text(
                        p.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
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
                          color: Colors.white70,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          HeaderPill(
                            label: isNew ? 'New patient' : 'Returning',
                            color: isNew ? AppColors.violet : AppColors.aqua,
                          ),
                          HeaderPill(
                            icon: Icons.event_rounded,
                            label:
                                'Since ${monthShort(store.patientSince(p))} ${store.patientSince(p).year}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _StatPill(
                            label: 'Visits',
                            value: '${store.totalVisits(p)}',
                          ),
                          if (store.supportsBilling) ...[
                            const SizedBox(width: 8),
                            _StatPill(
                              label: 'Paid',
                              value: formatInrCompact(store.paidBy(p)),
                            ),
                            const SizedBox(width: 8),
                            _StatPill(
                              label: 'Due',
                              value: formatInrCompact(store.dueOf(p)),
                              alert: store.dueOf(p) > 0,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                IconButton(
                  tooltip: 'Call',
                  icon: const Icon(Icons.call_outlined),
                  onPressed: () => _demo(context, 'Calling ${p.firstName}'),
                ),
                IconButton(
                  tooltip: 'WhatsApp',
                  icon: const Icon(Icons.chat_outlined),
                  onPressed: () => _demo(context, 'Opening WhatsApp'),
                ),
                IconButton(
                  tooltip: 'Add note',
                  icon: const Icon(Icons.edit_note_rounded),
                  onPressed: () => _demo(context, 'Note saved'),
                ),
              ],
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabsHeader(palette.canvas),
            ),
          ],
          body: TabBarView(
            children: [
              _Overview(patient: p, store: store),
              _Visits(patient: p, store: store),
              _Services(patient: p, store: store),
              _Payments(patient: p, store: store),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill(
      {required this.label, required this.value, this.alert = false});

  final String label;
  final String value;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 8),
        radius: AppRadius.md,
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: alert ? const Color(0xFFFFB199) : Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabsHeader extends SliverPersistentHeaderDelegate {
  _TabsHeader(this.background);

  final Color background;

  @override
  double get minExtent => 48;

  @override
  double get maxExtent => 48;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    return ColoredBox(
      color: background,
      child: const TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        tabs: [
          Tab(text: 'Overview'),
          Tab(text: 'Visits'),
          Tab(text: 'Services'),
          Tab(text: 'Payments'),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_TabsHeader old) => old.background != background;
}

class _Overview extends StatelessWidget {
  const _Overview({required this.patient, required this.store});

  final Patient patient;
  final PracticeStore store;

  @override
  Widget build(BuildContext context) {
    final plan = store.planOf(patient);
    final next = store.nextVisit(patient);
    final last = store.lastVisit(patient);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        FadeSlideIn(
          child: AppCard(
            color: patient.alerts.isEmpty
                ? null
                : AppColors.coral.withValues(
                    alpha: context.palette.isDark ? 0.16 : 0.08,
                  ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TintedIcon(
                  icon: patient.alerts.isEmpty
                      ? Icons.verified_outlined
                      : Icons.warning_amber_rounded,
                  color:
                      patient.alerts.isEmpty ? AppColors.aqua : AppColors.coral,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Medical alerts', style: context.text.titleSmall),
                      const SizedBox(height: 4),
                      if (patient.alerts.isEmpty)
                        Text('None recorded', style: context.text.bodySmall)
                      else
                        for (final alert in patient.alerts)
                          Text(
                            '• $alert',
                            style: context.text.bodyMedium?.copyWith(
                              color: context.palette.textPrimary,
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (plan != null) ...[
          const SizedBox(height: 12),
          FadeSlideIn(
            index: 1,
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      TintedIcon(
                        icon: plan.service.icon,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Treatment plan',
                                style: context.text.bodySmall),
                            Text(plan.title, style: context.text.titleSmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SteppedProgress(
                    done: store.sittingsDone(plan),
                    total: plan.totalSittings,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sitting ${store.sittingsDone(plan)} of ${plan.totalSittings} done',
                    style: context.text.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        FadeSlideIn(
          index: 2,
          child: AppCard(
            onTap: next == null ? null : () => openAppointment(context, next),
            child: Row(
              children: [
                const TintedIcon(
                  icon: Icons.event_available_rounded,
                  color: AppColors.violet,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Next appointment', style: context.text.bodySmall),
                      Text(
                        next == null
                            ? 'Not booked'
                            : '${relativeDayLabel(store.today, next.dateTime)}, '
                                '${formatClock(next.dateTime)}',
                        style: context.text.titleSmall,
                      ),
                      if (next != null)
                        Text(next.service.name, style: context.text.bodySmall),
                    ],
                  ),
                ),
                if (next != null) StatusChip(status: next.status, dense: true),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FadeSlideIn(
          index: 3,
          child: AppCard(
            child: Column(
              children: [
                _Line('Phone', patient.maskedPhone),
                if (patient.email.isNotEmpty) _Line('Email', patient.email),
                _Line(
                  'Date of birth',
                  patient.dateOfBirth == null
                      ? '—'
                      : formatDate(patient.dateOfBirth!),
                ),
                _Line(
                  'Last visit',
                  last == null ? '—' : formatDate(last.dateTime),
                  last: true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 10),
      child: Row(
        children: [
          Expanded(child: Text(label, style: context.text.bodySmall)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: context.text.titleSmall?.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _Visits extends StatelessWidget {
  const _Visits({required this.patient, required this.store});

  final Patient patient;
  final PracticeStore store;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final visits = store.visitsOf(patient);
    if (visits.isEmpty) {
      return const EmptyState(
        icon: Icons.history_rounded,
        title: 'No visits yet',
        message: 'Visits will appear here after the first appointment.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      itemCount: visits.length,
      itemBuilder: (context, i) {
        final v = visits[i];
        return FadeSlideIn(
          index: i,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 20,
                  child: Column(
                    children: [
                      const SizedBox(height: 18),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: statusColor(v.status),
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (i < visits.length - 1)
                        Expanded(
                          child: Container(width: 2, color: palette.border),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      onTap: () => openAppointment(context, v),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  v.service.name,
                                  style: context.text.titleSmall,
                                ),
                              ),
                              StatusChip(status: v.status, dense: true),
                            ],
                          ),
                          Text(
                            '${formatDate(v.dateTime)} · ${formatClock(v.dateTime)}',
                            style: context.text.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              TagPill(
                                label: v.visitType.label,
                                color: v.visitType == VisitType.firstVisit
                                    ? AppColors.violet
                                    : AppColors.primary,
                                dense: true,
                              ),
                              if (v.sittingLabel != null)
                                TagPill(
                                  label: v.sittingLabel!,
                                  color: AppColors.amber,
                                  dense: true,
                                ),
                            ],
                          ),
                          if (v.note != null || v.concern != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              v.note ?? v.concern!,
                              style: context.text.bodySmall?.copyWith(
                                color: palette.textPrimary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Services extends StatelessWidget {
  const _Services({required this.patient, required this.store});

  final Patient patient;
  final PracticeStore store;

  @override
  Widget build(BuildContext context) {
    final services = store.servicesTaken(patient);
    if (services.isEmpty) {
      return const EmptyState(
        icon: Icons.medical_services_outlined,
        title: 'No services yet',
        message: 'Completed treatments will be listed here.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        for (final (i, s) in services.indexed)
          FadeSlideIn(
            index: i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                child: Row(
                  children: [
                    TintedIcon(
                      icon: s.service.icon,
                      color: s.service.category.color,
                      size: 44,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.service.name, style: context.text.titleSmall),
                          Text(
                            'Last on ${formatDate(s.last)}',
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: s.service.category.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '×${s.count}',
                        style: TextStyle(
                          color: s.service.category.color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Payments extends StatelessWidget {
  const _Payments({required this.patient, required this.store});

  final Patient patient;
  final PracticeStore store;

  @override
  Widget build(BuildContext context) {
    if (!store.supportsBilling) {
      return const EmptyState(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Coming soon',
        message: 'Patient invoices and payments are not enabled yet.',
      );
    }
    final invoices = store.invoicesOf(patient);
    final paid = store.paidBy(patient);
    final due = store.dueOf(patient);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: _Total(
                label: 'Total paid',
                value: paid,
                color: AppColors.aqua,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Total(
                label: 'Outstanding',
                value: due,
                color: due > 0 ? AppColors.coral : AppColors.grey,
              ),
            ),
          ],
        ),
        const SectionHeader(
          title: 'Invoices',
          padding: EdgeInsets.fromLTRB(0, 20, 0, 12),
        ),
        if (invoices.isEmpty)
          Text('No invoices yet.', style: context.text.bodyMedium),
        for (final (i, inv) in invoices.indexed)
          FadeSlideIn(
            index: i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    TintedIcon(
                      icon: store.paymentsFor(inv).isEmpty
                          ? Icons.receipt_long_outlined
                          : store.paymentsFor(inv).first.method.icon,
                      color: invoiceColor(store.statusOf(inv)),
                      size: 38,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(inv.service.name,
                              style: context.text.titleSmall),
                          Text(
                            '${inv.id} · ${formatDayMonth(inv.date)} ${inv.date.year}'
                            '${store.paymentsFor(inv).isEmpty ? '' : ' · ${store.paymentsFor(inv).first.method.label}'}',
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatInr(inv.amount),
                          style: context.text.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        TagPill(
                          label: store.statusOf(inv).label,
                          color: invoiceColor(store.statusOf(inv)),
                          dense: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(label, style: context.text.bodySmall),
            ],
          ),
          const SizedBox(height: 4),
          CountUp(
            value: value,
            format: formatInr,
            style: context.text.titleLarge?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
