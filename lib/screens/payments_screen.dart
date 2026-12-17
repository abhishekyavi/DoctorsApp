import 'package:material_ui/material_ui.dart';

import '../models/payment.dart';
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
import 'patient_profile_screen.dart';

class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = PracticeScope.of(context);
    if (!store.supportsBilling) {
      return ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.navBarClearance),
        children: const [
          GradientHeader(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Payments',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Billing & invoices',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          EmptyState(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Coming soon',
            message:
                'Invoices and payment tracking will appear here once clinic billing is enabled.',
          ),
        ],
      );
    }
    final week = store.last7Days;
    final breakdown = store.methodBreakdown;
    final monthTotal = breakdown.values.fold(0, (a, b) => a + b);
    final dues = store.outstandingInvoices;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.navBarClearance),
      children: [
        GradientHeader(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Payments',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Collected in ${monthYear(store.today)}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              CountUp(
                value: store.collectedThisMonth,
                format: formatInr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  HeaderPill(
                    icon: Icons.pending_actions_rounded,
                    label: '${formatInr(store.pendingDues)} pending',
                    color: AppColors.coral,
                  ),
                  HeaderPill(
                    icon: Icons.receipt_long_rounded,
                    label: '${dues.length} open invoices',
                  ),
                ],
              ),
            ],
          ),
        ),
        SkeletonGate(
          tab: 'payments',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 190,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  children: [
                    FadeSlideIn(
                      child: KpiCard(
                        icon: Icons.today_rounded,
                        color: AppColors.aqua,
                        label: 'Today',
                        value: store.collectedToday,
                        format: formatInr,
                        footer: Sparkline(
                          values: [for (final d in week) d.amount],
                          color: AppColors.aqua,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FadeSlideIn(
                      index: 1,
                      child: KpiCard(
                        icon: Icons.date_range_rounded,
                        color: AppColors.primary,
                        label: 'This week',
                        value: store.collectedThisWeek,
                        format: formatInr,
                        footer: Sparkline(
                          values: [for (final d in week) d.amount],
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FadeSlideIn(
                      index: 2,
                      child: KpiCard(
                        icon: Icons.calendar_month_rounded,
                        color: AppColors.violet,
                        label: 'This month',
                        value: store.collectedThisMonth,
                        format: formatInr,
                        footer: Sparkline(
                          values: [for (final d in week) d.amount],
                          color: AppColors.violet,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              FadeSlideIn(
                index: 1,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: AppCard(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Last 7 days',
                                style: context.text.titleSmall,
                              ),
                            ),
                            Text(
                              formatInr(week.fold(0, (s, d) => s + d.amount)),
                              style: context.text.titleSmall?.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        BarChart(
                          values: [for (final d in week) d.amount],
                          labels: [for (final d in week) weekdayShort(d.day)],
                          valueLabel: formatInrCompact,
                          highlight: week.length - 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              FadeSlideIn(
                index: 2,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Payment methods', style: context.text.titleSmall),
                        Text('This month', style: context.text.bodySmall),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            DonutChart(
                              size: 132,
                              values: [
                                for (final m in PaymentMethod.values)
                                  breakdown[m]!,
                              ],
                              colors: [
                                for (final m in PaymentMethod.values) m.color,
                              ],
                              center: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    formatInrCompact(monthTotal),
                                    style: context.text.titleMedium,
                                  ),
                                  Text('total', style: context.text.bodySmall),
                                ],
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                children: [
                                  for (final m in PaymentMethod.values)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 5,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              color: m.color,
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              m.label,
                                              style: context.text.bodySmall,
                                            ),
                                          ),
                                          Text(
                                            monthTotal == 0
                                                ? '0%'
                                                : '${(breakdown[m]! * 100 / monthTotal).round()}%',
                                            style: context.text.titleSmall
                                                ?.copyWith(fontSize: 13),
                                          ),
                                        ],
                                      ),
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
              SectionHeader(
                title: 'Outstanding dues',
                trailing: formatInr(store.pendingDues),
              ),
              for (final (i, inv) in dues.take(6).indexed)
                FadeSlideIn(
                  index: i,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      onTap: () => Navigator.of(context).push(
                        fadeSlideRoute(
                            PatientProfileScreen(patient: inv.patient)),
                      ),
                      child: Row(
                        children: [
                          PatientAvatar(patient: inv.patient, size: 40),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  inv.patient.name,
                                  style: context.text.titleSmall,
                                ),
                                Text(
                                  '${inv.service.name} · ${formatDayMonth(inv.date)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatInr(store.balanceOf(inv)),
                                style: context.text.titleSmall?.copyWith(
                                  color: AppColors.coral,
                                ),
                              ),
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
              const SectionHeader(title: 'Recent transactions'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      for (final (i, pay)
                          in store.recentPayments().indexed) ...[
                        if (i > 0) const Divider(indent: 64),
                        ListTile(
                          leading: TintedIcon(
                            icon: pay.method.icon,
                            color: pay.method.color,
                            size: 38,
                          ),
                          title: Text(
                            pay.invoice.patient.name,
                            style: context.text.titleSmall,
                          ),
                          subtitle: Text(
                            '${pay.method.label} · ${relativeDayLabel(store.today, pay.date)}',
                            style: context.text.bodySmall,
                          ),
                          trailing: Text(
                            '+${formatInr(pay.amount)}',
                            style: context.text.titleSmall?.copyWith(
                              color: AppColors.success,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
