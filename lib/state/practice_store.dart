import 'package:material_ui/material_ui.dart';

import '../data/demo_data.dart';
import '../data/demo_generator.dart';
import '../models/appointment.dart';
import '../models/dental_service.dart';
import '../models/patient.dart';
import '../models/payment.dart';
import '../models/treatment_plan.dart';
import '../utils/formatters.dart';

enum PatientFilter {
  all('All'),
  activeToday('Active today'),
  newPatients('New'),
  returning('Returning'),
  inTreatment('In treatment'),
  paymentDue('Payment due');

  const PatientFilter(this.label);

  final String label;
}

enum PatientSort {
  nextVisit('Next visit'),
  lastVisit('Last visit'),
  name('Name');

  const PatientSort(this.label);

  final String label;
}

typedef ServiceHistory = ({DentalService service, int count, DateTime last});

/// In-memory practice state: patients, appointments, invoices and payments.
class PracticeStore extends ChangeNotifier {
  PracticeStore({DateTime Function()? clock}) : clock = clock ?? DateTime.now {
    _load();
  }

  /// Injectable so tests can fix "now".
  final DateTime Function() clock;

  final List<Patient> patients = demoPatients;
  late List<Appointment> _appointments;
  late List<Invoice> _invoices;
  late List<Payment> _payments;
  late List<TreatmentPlan> plans;

  ThemeMode _themeMode = ThemeMode.system;

  /// Tabs that already showed their loading skeleton this session.
  final Set<String> loadedTabs = {};

  void _load() {
    final data = generateDemoData(clock());
    _appointments = data.appointments;
    _invoices = data.invoices;
    _payments = data.payments;
    plans = data.plans;
  }

  void reset() {
    _load();
    loadedTabs.clear();
    notifyListeners();
  }

  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  // ---------------------------------------------------------------- time ---

  DateTime get now => clock();

  DateTime get today => dateOnly(now);

  bool isOpen(DateTime day) => day.weekday != DateTime.sunday;

  List<Appointment> get appointments => List.unmodifiable(_appointments);

  Appointment appointmentById(String id) =>
      _appointments.firstWhere((a) => a.id == id);

  // ------------------------------------------------------------ schedule ---

  /// All appointments on [day], earliest first, including cancelled ones.
  List<Appointment> appointmentsOn(DateTime day) =>
      _appointments.where((a) => isSameDay(a.dateTime, day)).toList()
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  /// Appointments on [day] that weren't cancelled.
  int bookedCountOn(DateTime day) => appointmentsOn(day)
      .where((a) => a.status != AppointmentStatus.cancelled)
      .length;

  List<Appointment> get todaysAppointments => appointmentsOn(today);

  List<Appointment> get _todaysExpected => todaysAppointments
      .where((a) => a.status != AppointmentStatus.cancelled)
      .toList();

  int get todaysCount => _todaysExpected.length;

  int get todaysDoneCount => _todaysExpected
      .where(
        (a) =>
            a.status == AppointmentStatus.completed ||
            a.status == AppointmentStatus.noShow,
      )
      .length;

  int get newTodayCount => _todaysExpected.where(isNewFor).length;

  int get returningTodayCount => todaysCount - newTodayCount;

  /// The patient currently in the chair, if any.
  Appointment? get currentAppointment => todaysAppointments
      .where((a) => a.status == AppointmentStatus.inChair)
      .firstOrNull;

  /// The next patient waiting or expected today.
  Appointment? get nextPatient => todaysAppointments
      .where(
        (a) =>
            a.status == AppointmentStatus.scheduled ||
            a.status == AppointmentStatus.checkedIn,
      )
      .firstOrNull;

  /// The first open appointment after today.
  Appointment? get nextUpcoming => _appointments
      .where(
        (a) => a.status.isOpen && a.dateTime.isAfter(addDays(today, 1)),
      )
      .firstOrNull;

  /// Days of the week containing [day], Monday first.
  List<DateTime> weekOf(DateTime day) {
    final start = weekStart(day);
    return [for (var i = 0; i < 7; i++) addDays(start, i)];
  }

  /// Whether the 30 minutes from [slot] on [day] are free.
  bool isSlotFree(DateTime day, TimeOfDay slot) =>
      appointmentAt(day, slot) == null;

  /// The appointment that starts at, or runs through, [slot] on [day].
  Appointment? appointmentAt(DateTime day, TimeOfDay slot) {
    final start = atTime(day, slot);
    final end = start.add(const Duration(minutes: 30));
    for (final a in appointmentsOn(day)) {
      if (a.status.blocksSlot &&
          a.dateTime.isBefore(end) &&
          a.endTime.isAfter(start)) {
        return a;
      }
    }
    return null;
  }

  // ------------------------------------------------------------ patients ---

  bool _completedBefore(Patient patient, DateTime day) => _appointments.any(
        (a) =>
            a.patient.id == patient.id &&
            a.status == AppointmentStatus.completed &&
            a.dateTime.isBefore(day),
      );

  /// New if the patient had no completed visit before that day.
  bool isNewFor(Appointment appointment) =>
      !_completedBefore(appointment.patient, dateOnly(appointment.dateTime));

  /// New if the patient has no completed visit before today.
  bool isNewPatient(Patient patient) => !_completedBefore(patient, today);

  /// Every appointment of [patient], most recent first.
  List<Appointment> visitsOf(Patient patient) => _appointments
      .where((a) => a.patient.id == patient.id)
      .toList()
      .reversed
      .toList();

  Appointment? lastVisit(Patient patient) => visitsOf(patient)
      .where(
        (a) =>
            a.status == AppointmentStatus.completed && a.dateTime.isBefore(now),
      )
      .firstOrNull;

  Appointment? nextVisit(Patient patient) => _appointments
      .where(
        (a) =>
            a.patient.id == patient.id &&
            a.status.isOpen &&
            a.endTime.isAfter(now),
      )
      .firstOrNull;

  int totalVisits(Patient patient) => _appointments
      .where(
        (a) =>
            a.patient.id == patient.id &&
            a.status == AppointmentStatus.completed,
      )
      .length;

  DateTime patientSince(Patient patient) {
    final first = _appointments
        .where((a) => a.patient.id == patient.id && a.status.blocksSlot)
        .firstOrNull;
    if (first == null || first.dateTime.isAfter(now)) {
      return addDays(today, -2);
    }
    return dateOnly(first.dateTime);
  }

  bool isActiveToday(Patient patient) => todaysAppointments.any(
        (a) =>
            a.patient.id == patient.id &&
            a.status != AppointmentStatus.cancelled,
      );

  TreatmentPlan? planOf(Patient patient) =>
      plans.where((p) => p.patient.id == patient.id).firstOrNull;

  int sittingsDone(TreatmentPlan plan) => _appointments
      .where(
        (a) =>
            a.patient.id == plan.patient.id &&
            a.service.id == plan.service.id &&
            a.sitting != null &&
            a.status == AppointmentStatus.completed,
      )
      .length;

  /// In treatment while the plan still has sittings left.
  bool isInTreatment(Patient patient) {
    final plan = planOf(patient);
    return plan != null && sittingsDone(plan) < plan.totalSittings;
  }

  List<ServiceHistory> servicesTaken(Patient patient) {
    final byService = <int, ServiceHistory>{};
    for (final a in _appointments) {
      if (a.patient.id != patient.id ||
          a.status != AppointmentStatus.completed) {
        continue;
      }
      final current = byService[a.service.id];
      byService[a.service.id] = (
        service: a.service,
        count: (current?.count ?? 0) + 1,
        last: a.dateTime,
      );
    }
    return byService.values.toList()..sort((a, b) => b.last.compareTo(a.last));
  }

  List<Patient> filteredPatients({
    String query = '',
    PatientFilter filter = PatientFilter.all,
    PatientSort sort = PatientSort.nextVisit,
  }) {
    final q = query.trim().toLowerCase();
    final digits = q.replaceAll(RegExp(r'\D'), '');
    final result = patients.where((p) {
      final matchesQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          (digits.length >= 3 &&
              p.phone.replaceAll(RegExp(r'\D'), '').contains(digits));
      if (!matchesQuery) {
        return false;
      }
      return switch (filter) {
        PatientFilter.all => true,
        PatientFilter.activeToday => isActiveToday(p),
        PatientFilter.newPatients => isNewPatient(p),
        PatientFilter.returning => !isNewPatient(p),
        PatientFilter.inTreatment => isInTreatment(p),
        PatientFilter.paymentDue => dueOf(p) > 0,
      };
    }).toList();
    final far = DateTime(9999);
    final past = DateTime(0);
    switch (sort) {
      case PatientSort.nextVisit:
        result.sort(
          (a, b) => (nextVisit(a)?.dateTime ?? far)
              .compareTo(nextVisit(b)?.dateTime ?? far),
        );
      case PatientSort.lastVisit:
        result.sort(
          (a, b) => (lastVisit(b)?.dateTime ?? past)
              .compareTo(lastVisit(a)?.dateTime ?? past),
        );
      case PatientSort.name:
        result.sort((a, b) => a.name.compareTo(b.name));
    }
    return result;
  }

  // ------------------------------------------------------------ payments ---

  List<Invoice> invoicesOf(Patient patient) => _invoices
      .where((i) => i.patient.id == patient.id)
      .toList()
      .reversed
      .toList();

  Invoice? invoiceFor(String appointmentId) =>
      _invoices.where((i) => i.appointmentId == appointmentId).firstOrNull;

  List<Payment> paymentsFor(Invoice invoice) =>
      _payments.where((p) => p.invoice.id == invoice.id).toList();

  int paidFor(Invoice invoice) =>
      paymentsFor(invoice).fold(0, (sum, p) => sum + p.amount);

  int balanceOf(Invoice invoice) => invoice.amount - paidFor(invoice);

  InvoiceStatus statusOf(Invoice invoice) {
    final paid = paidFor(invoice);
    if (paid >= invoice.amount) return InvoiceStatus.paid;
    if (paid > 0) return InvoiceStatus.partial;
    return InvoiceStatus.due;
  }

  int paidBy(Patient patient) =>
      invoicesOf(patient).fold(0, (sum, i) => sum + paidFor(i));

  int dueOf(Patient patient) =>
      invoicesOf(patient).fold(0, (sum, i) => sum + balanceOf(i));

  int collectedBetween(DateTime start, DateTime endExclusive) => _payments
      .where((p) => !p.date.isBefore(start) && p.date.isBefore(endExclusive))
      .fold(0, (sum, p) => sum + p.amount);

  int collectedOn(DateTime day) =>
      collectedBetween(dateOnly(day), addDays(dateOnly(day), 1));

  int get collectedToday => collectedOn(today);

  int get collectedThisWeek =>
      collectedBetween(weekStart(today), addDays(today, 1));

  int get collectedThisMonth =>
      collectedBetween(DateTime(today.year, today.month), addDays(today, 1));

  /// Collections for the last 7 days, oldest first, ending today.
  List<({DateTime day, int amount})> get last7Days => [
        for (var i = 6; i >= 0; i--)
          (day: addDays(today, -i), amount: collectedOn(addDays(today, -i))),
      ];

  /// This month's collections by payment method.
  Map<PaymentMethod, int> get methodBreakdown {
    final start = DateTime(today.year, today.month);
    final end = addDays(today, 1);
    final totals = {for (final m in PaymentMethod.values) m: 0};
    for (final p in _payments) {
      if (!p.date.isBefore(start) && p.date.isBefore(end)) {
        totals[p.method] = totals[p.method]! + p.amount;
      }
    }
    return totals;
  }

  List<Invoice> get outstandingInvoices =>
      _invoices.where((i) => balanceOf(i) > 0).toList()
        ..sort((a, b) => balanceOf(b).compareTo(balanceOf(a)));

  int get pendingDues =>
      outstandingInvoices.fold(0, (sum, i) => sum + balanceOf(i));

  List<Payment> recentPayments([int limit = 8]) =>
      (_payments.where((p) => !p.date.isAfter(now)).toList()
            ..sort((a, b) => b.date.compareTo(a.date)))
          .take(limit)
          .toList();

  // ------------------------------------------------------------- actions ---

  void _setStatus(String id, AppointmentStatus status) {
    final index = _appointments.indexWhere((a) => a.id == id);
    _appointments[index] = _appointments[index].copyWith(status: status);
    notifyListeners();
  }

  void checkIn(String id) => _setStatus(id, AppointmentStatus.checkedIn);

  void startVisit(String id) => _setStatus(id, AppointmentStatus.inChair);

  void markNoShow(String id) => _setStatus(id, AppointmentStatus.noShow);

  /// Completes the visit and raises its invoice (unpaid until recorded).
  Invoice complete(String id) {
    final appointment = appointmentById(id);
    final invoice = invoiceFor(id) ??
        Invoice(
          id: 'INV-${7001 + _invoices.length}',
          appointmentId: id,
          patient: appointment.patient,
          service: appointment.service,
          date: today,
          amount: appointment.service.price,
        );
    if (!_invoices.contains(invoice)) {
      _invoices.add(invoice);
    }
    _setStatus(id, AppointmentStatus.completed);
    return invoice;
  }

  void recordPayment(Invoice invoice, int amount, PaymentMethod method) {
    final capped = amount.clamp(0, balanceOf(invoice));
    if (capped <= 0) {
      return;
    }
    _payments.add(
      Payment(invoice: invoice, date: now, amount: capped, method: method),
    );
    notifyListeners();
  }

  Appointment addAppointment({
    required Patient patient,
    required DentalService service,
    required DateTime day,
    required TimeOfDay slot,
  }) {
    final appointment = Appointment(
      id: 'BS-${3001 + _appointments.length}',
      patient: patient,
      service: service,
      dateTime: atTime(day, slot),
      visitType:
          isNewPatient(patient) ? VisitType.firstVisit : VisitType.followUp,
      status: AppointmentStatus.scheduled,
      chair: 1,
    );
    _appointments
      ..add(appointment)
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    notifyListeners();
    return appointment;
  }

  /// Future start slots on [day] with room for the whole of [service].
  List<TimeOfDay> freeSlotsFor(DateTime day, DentalService service) {
    final slots = slotsForDay(day);
    final needed = slotsNeeded(service);
    bool fits(int start) {
      final first = atTime(day, slots[start]);
      if (!first.isAfter(now)) {
        return false;
      }
      for (var k = 0; k < needed; k++) {
        final slot = slots[start + k];
        if (!isSlotFree(day, slot) ||
            atTime(day, slot).difference(first).inMinutes != 30 * k) {
          return false;
        }
      }
      return true;
    }

    return [
      for (var i = 0; i + needed <= slots.length; i++)
        if (fits(i)) slots[i],
    ];
  }
}

class PracticeScope extends InheritedNotifier<PracticeStore> {
  const PracticeScope({
    super.key,
    required PracticeStore super.notifier,
    required super.child,
  });

  static PracticeStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PracticeScope>()!.notifier!;

  /// Reads the store without rebuilding when it changes.
  static PracticeStore read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PracticeScope>()!.notifier!;
}
