import 'package:material_ui/material_ui.dart';

import '../models/patient.dart';
import '../state/practice_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/avatars.dart';
import '../widgets/fade_slide_route.dart';
import '../widgets/motion.dart';
import '../widgets/pills.dart';
import 'patient_profile_screen.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  final _search = TextEditingController();
  PatientFilter _filter = PatientFilter.all;
  PatientSort _sort = PatientSort.nextVisit;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = PracticeScope.of(context);
    final palette = context.palette;
    final list = store.filteredPatients(
      query: _search.text,
      filter: _filter,
      sort: _sort,
    );
    final filters = store.supportsBilling
        ? PatientFilter.values
        : PatientFilter.values
            .where((f) =>
                f != PatientFilter.inTreatment &&
                f != PatientFilter.paymentDue)
            .toList();
    final newCount = store.patients.where((p) => store.isNewPatient(p)).length;
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: store.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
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
                          'Patients',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${store.patients.length} patients · $newCount new',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  if (!store.isDemo) ...[
                    GlassIconButton(
                      icon: Icons.refresh_rounded,
                      tooltip: 'Refresh patients',
                      onPressed: store.refresh,
                    ),
                    const SizedBox(width: 8),
                  ],
                  PopupMenuButton<PatientSort>(
                    tooltip: 'Sort',
                    initialValue: _sort,
                    onSelected: (s) => setState(() => _sort = s),
                    itemBuilder: (context) => [
                      for (final s in PatientSort.values)
                        PopupMenuItem(
                          value: s,
                          child: Text('Sort by ${s.label.toLowerCase()}'),
                        ),
                    ],
                    child: const IgnorePointer(
                      child: GlassIconButton(
                        icon: Icons.sort_rounded,
                        tooltip: 'Sort',
                        onPressed: _noop,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: palette.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search by name or phone',
                  prefixIcon: const Icon(Icons.search_rounded),
                  fillColor: palette.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(_search.clear),
                        ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 60,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            scrollDirection: Axis.horizontal,
            itemCount: filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final f = filters[i];
              final selected = f == _filter;
              return Semantics(
                key: ValueKey('filter-${f.name}'),
                button: true,
                selected: selected,
                child: GestureDetector(
                  onTap: () => setState(() => _filter = f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: selected ? AppColors.brandGradient : null,
                      color: selected ? null : palette.card,
                      borderRadius: BorderRadius.circular(99),
                      border:
                          selected ? null : Border.all(color: palette.border),
                    ),
                    child: Text(
                      f.label,
                      style: TextStyle(
                        color: selected ? Colors.white : palette.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SkeletonGate(
          tab: 'patients',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Text(
                  '${list.length} shown · sorted by ${_sort.label.toLowerCase()}',
                  style: context.text.bodySmall,
                ),
              ),
              if (list.isEmpty)
                const EmptyState(
                  icon: Icons.person_search_rounded,
                  title: 'No patients found',
                  message: 'Try a different name, phone number or filter.',
                ),
              for (final (i, p) in list.indexed)
                FadeSlideIn(
                  key: ValueKey('p${p.id}-$_filter'),
                  index: i,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: PatientCard(patient: p, store: store),
                  ),
                ),
            ],
          ),
        ),
      ],
      ),
    );
  }
}

void _noop() {}

class PatientCard extends StatelessWidget {
  const PatientCard({super.key, required this.patient, required this.store});

  final Patient patient;
  final PracticeStore store;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final last = store.lastVisit(patient);
    final next = store.nextVisit(patient);
    final due = store.dueOf(patient);
    return AppCard(
      onTap: () => Navigator.of(context).push(
        fadeSlideRoute(PatientProfileScreen(patient: patient)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              PatientAvatar(patient: patient, size: 48, hero: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall?.copyWith(fontSize: 15),
                    ),
                    Text(
                      patient.ageLabel(store.today).isEmpty
                          ? patient.gender
                          : '${patient.ageLabel(store.today)} · ${patient.gender}',
                      style: context.text.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        PatientTypeBadge(isNew: store.isNewPatient(patient)),
                        if (store.isInTreatment(patient))
                          const TagPill(
                            label: 'In treatment',
                            color: AppColors.primary,
                            icon: Icons.healing_rounded,
                            dense: true,
                          ),
                        if (due > 0)
                          TagPill(
                            label: '${formatInr(due)} due',
                            color: AppColors.coral,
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
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: palette.muted,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              children: [
                _Stat(
                  label: 'Last visit',
                  value: last == null ? '—' : formatDayMonth(last.dateTime),
                ),
                _Stat(
                  label: next != null && isSameDay(next.dateTime, store.today)
                      ? 'Next: today'
                      : 'Next visit',
                  value: next == null
                      ? '—'
                      : isSameDay(next.dateTime, store.today)
                          ? formatClock(next.dateTime)
                          : formatDayMonth(next.dateTime),
                  highlight:
                      next != null && isSameDay(next.dateTime, store.today),
                ),
                _Stat(label: 'Visits', value: '${store.totalVisits(patient)}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(
      {required this.label, required this.value, this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.text.bodySmall?.copyWith(fontSize: 11)),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall?.copyWith(
              fontSize: 13,
              color: highlight ? AppColors.primary : null,
            ),
          ),
        ],
      ),
    );
  }
}
