import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../state/practice_store.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide_route.dart';
import '../widgets/floating_nav_bar.dart';
import 'add_appointment_sheet.dart';
import 'more_screen.dart';
import 'patients_screen.dart';
import 'payments_screen.dart';
import 'schedule_screen.dart';
import 'sign_in_screen.dart';
import 'today_screen.dart';

/// The signed-in app: five tabs under a floating navigation bar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  static const _pollInterval = Duration(seconds: 15);

  int _index = 0;
  Timer? _pollTimer;

  static const _items = [
    NavItem('Today', Icons.dashboard_outlined, Icons.dashboard_rounded),
    NavItem('Schedule', Icons.calendar_month_outlined,
        Icons.calendar_month_rounded),
    NavItem('Patients', Icons.people_alt_outlined, Icons.people_alt_rounded),
    NavItem('Payments', Icons.account_balance_wallet_outlined,
        Icons.account_balance_wallet_rounded),
    NavItem('More', Icons.grid_view_outlined, Icons.grid_view_rounded),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = PracticeScope.of(context);
    if (!store.isDemo && _pollTimer == null) {
      _pollTimer = Timer.periodic(_pollInterval, (_) {
        if (!mounted) return;
        final current = PracticeScope.of(context);
        if (!current.isDemo && current.isSignedIn) {
          unawaited(current.refresh(silent: true));
        }
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      final store = PracticeScope.of(context);
      if (!store.isDemo && store.isSignedIn) {
        unawaited(store.refresh(silent: true));
      }
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void select(int index) {
    setState(() => _index = index);
    if (index <= 2) {
      final store = PracticeScope.of(context);
      if (!store.isDemo && store.isSignedIn) {
        unawaited(store.refresh(silent: true));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = PracticeScope.of(context);
    if (store.sessionExpired) {
      store.consumeSessionExpired();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          fadeSlideRoute(const SignInScreen()),
          (_) => false,
        );
      });
    }
    final pages = [
      TodayScreen(onOpenSchedule: () => select(1)),
      const ScheduleScreen(),
      const PatientsScreen(),
      const PaymentsScreen(),
      const MoreScreen(),
    ];
    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.02),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
      ),
      floatingActionButton: _index == 4 || !store.supportsBooking
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child:
                  _AddButton(onPressed: () => showAddAppointmentSheet(context)),
            ),
      bottomNavigationBar: FloatingNavBar(
        items: _items,
        selectedIndex: _index,
        onSelected: select,
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Add appointment',
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onPressed,
            child: const SizedBox.square(
              dimension: 58,
              child: Icon(Icons.add_rounded, color: Colors.white, size: 30),
            ),
          ),
        ),
      ),
    );
  }
}
