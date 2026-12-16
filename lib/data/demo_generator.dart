import 'package:material_ui/material_ui.dart';

import '../models/appointment.dart';
import '../models/dental_service.dart';
import '../models/patient.dart';
import '../models/payment.dart';
import '../models/treatment_plan.dart';
import '../utils/formatters.dart';
import 'demo_data.dart';

class DemoDataset {
  const DemoDataset({
    required this.appointments,
    required this.invoices,
    required this.payments,
    required this.plans,
  });

  final List<Appointment> appointments;
  final List<Invoice> invoices;
  final List<Payment> payments;
  final List<TreatmentPlan> plans;
}

/// Bookable slots on [day]: none on Sunday, mornings only on Saturday.
List<TimeOfDay> slotsForDay(DateTime day) {
  final all = [for (final group in slotGroups) ...group.slots];
  return switch (day.weekday) {
    DateTime.sunday => const [],
    DateTime.saturday => all.take(8).toList(),
    _ => all,
  };
}

/// Number of consecutive 30-minute slots a service needs.
int slotsNeeded(DentalService service) => (service.durationMinutes + 29) ~/ 30;

/// Builds roughly 6 months of history and 2 weeks of bookings around [now].
///
/// Uses a fixed-seed generator so the same "now" always gives the same data.
DemoDataset generateDemoData(DateTime now) =>
    _Generator(now, demoPatients).build();

// Park–Miller generator: deterministic and safe on the web's 53-bit ints.
class _Rng {
  _Rng(this._state);

  int _state;

  int next(int max) {
    _state = (_state * 48271) % 2147483647;
    return _state % max;
  }

  T pick<T>(List<T> items) => items[next(items.length)];
}

class _Draft {
  _Draft({
    required this.patient,
    required this.service,
    required this.dateTime,
    required this.visitType,
    required this.status,
    this.concern,
    this.note,
    this.sitting,
    this.totalSittings,
  });

  final Patient patient;
  final DentalService service;
  final DateTime dateTime;
  final VisitType visitType;
  final AppointmentStatus status;
  final String? concern;
  final String? note;
  final int? sitting;
  final int? totalSittings;
}

class _Generator {
  _Generator(this.now, this.patients) : today = dateOnly(now);

  final DateTime now;
  final DateTime today;
  final List<Patient> patients;
  final _rng = _Rng(20261214);
  final _drafts = <_Draft>[];
  final _occupied = <DateTime, Set<int>>{};

  Patient _patient(int id) => patients[id - 1];

  /// The open day [offset] days from today, nudged away from Sundays.
  DateTime _openDay(int offset) {
    var day = addDays(today, offset);
    if (day.weekday == DateTime.sunday) {
      day = addDays(day, offset < 0 ? -1 : 1);
    }
    return day;
  }

  bool _fits(DateTime day, int start, int count) {
    final slots = slotsForDay(day);
    if (start + count > slots.length) {
      return false;
    }
    final taken = _occupied[day] ?? const {};
    final first = atTime(day, slots[start]);
    for (var k = 0; k < count; k++) {
      final slot = atTime(day, slots[start + k]);
      if (taken.contains(start + k) ||
          slot.difference(first).inMinutes != 30 * k) {
        return false;
      }
    }
    return true;
  }

  /// Reserves a start slot on [day] (trying [preferred] first) or returns null.
  DateTime? _reserve(DateTime day, DentalService service, {int? preferred}) {
    final count = slotsNeeded(service);
    final slots = slotsForDay(day);
    if (slots.isEmpty) {
      return null;
    }
    final order = [
      if (preferred != null) preferred,
      for (var i = 0; i < slots.length; i++)
        (i + _rng.next(slots.length)) % slots.length,
      for (var i = 0; i < slots.length; i++) i,
    ];
    for (final start in order) {
      if (_fits(day, start, count)) {
        final taken = _occupied.putIfAbsent(day, () => {});
        for (var k = 0; k < count; k++) {
          taken.add(start + k);
        }
        return atTime(day, slots[start]);
      }
    }
    return null;
  }

  void _add(
    Patient patient,
    DentalService service,
    int offset, {
    required VisitType visitType,
    AppointmentStatus? status,
    String? concern,
    int? sitting,
    int? total,
  }) {
    final day = _openDay(offset);
    final dateTime = _reserve(day, service);
    if (dateTime == null) {
      return;
    }
    final resolved = status ??
        (offset < 0
            ? AppointmentStatus.completed
            : AppointmentStatus.scheduled);
    _drafts.add(
      _Draft(
        patient: patient,
        service: service,
        dateTime: dateTime,
        visitType: visitType,
        status: resolved,
        concern: concern,
        note: resolved == AppointmentStatus.completed
            ? _rng.pick(demoNotes)
            : null,
        sitting: sitting,
        totalSittings: total,
      ),
    );
  }

  DemoDataset build() {
    final plans = <TreatmentPlan>[];
    // Today first, so its handcrafted slots are never taken by random visits.
    _addToday();
    for (final seed in treatmentPlanSeeds) {
      final patient = _patient(seed.patientId);
      final service = serviceById(seed.serviceId);
      plans.add(
        TreatmentPlan(
          patient: patient,
          service: service,
          title: seed.title,
          totalSittings: seed.total,
        ),
      );
      _add(
        patient,
        serviceById(1),
        seed.past.first - 7,
        visitType: VisitType.firstVisit,
        concern: _rng.pick(demoConcerns),
      );
      var sitting = 1;
      for (final offset in seed.past) {
        _add(
          patient,
          service,
          offset,
          visitType: VisitType.followUp,
          sitting: sitting++,
          total: seed.total,
        );
      }
      if (todaySeeds.any(
        (t) => t.patientId == seed.patientId && t.serviceId == seed.serviceId,
      )) {
        sitting++;
      }
      for (final offset in seed.future) {
        _add(
          patient,
          service,
          offset,
          visitType: VisitType.followUp,
          sitting: sitting++,
          total: seed.total,
        );
      }
    }
    _addHistory();
    _addRecentWeek();
    _addFuture();
    return _finish(plans);
  }

  void _addToday() {
    final slots = slotsForDay(today);
    for (final seed in todaySeeds) {
      final service = serviceById(seed.serviceId);
      final count = slotsNeeded(service);
      if (!_fits(today, seed.slot, count)) {
        continue;
      }
      final taken = _occupied.putIfAbsent(today, () => {});
      for (var k = 0; k < count; k++) {
        taken.add(seed.slot + k);
      }
      final start = atTime(today, slots[seed.slot]);
      final end = start.add(Duration(minutes: service.durationMinutes));
      final AppointmentStatus status;
      if (seed.patientId == todayCancelledPatientId) {
        status = AppointmentStatus.cancelled;
      } else if (!end.isAfter(now)) {
        status = seed.patientId == todayNoShowPatientId
            ? AppointmentStatus.noShow
            : AppointmentStatus.completed;
      } else if (!start.isAfter(now)) {
        status = AppointmentStatus.inChair;
      } else if (start.difference(now).inMinutes <= 30) {
        status = AppointmentStatus.checkedIn;
      } else {
        status = AppointmentStatus.scheduled;
      }
      final plan = treatmentPlanSeeds.where(
        (p) => p.patientId == seed.patientId && p.serviceId == seed.serviceId,
      );
      final isNew = seed.patientId >= firstNewPatientId;
      _drafts.add(
        _Draft(
          patient: _patient(seed.patientId),
          service: service,
          dateTime: start,
          visitType: isNew ? VisitType.firstVisit : VisitType.followUp,
          status: status,
          concern: seed.concern,
          note: status == AppointmentStatus.completed
              ? 'Scaling and polishing done. Stains removed.'
              : null,
          sitting: plan.isEmpty ? null : plan.first.past.length + 1,
          totalSittings: plan.isEmpty ? null : plan.first.total,
        ),
      );
    }
  }

  void _addHistory() {
    const followUpServices = [1, 2, 2, 4, 4, 3, 9, 1, 2];
    for (var id = treatmentPlanSeeds.length + 1; id < firstNewPatientId; id++) {
      final patient = _patient(id);
      final isChild = patient.ageOn(today) < 13;
      final count = 1 + _rng.next(5);
      final offsets = <int>{};
      while (offsets.length < count) {
        offsets.add(-(2 + _rng.next(178)));
      }
      final sorted = offsets.toList()..sort();
      for (final (i, offset) in sorted.indexed) {
        final first = i == 0;
        final serviceId = isChild
            ? (first ? 10 : _rng.pick(const [10, 10, 2, 4]))
            : (first ? 1 : _rng.pick(followUpServices));
        final roll = _rng.next(100);
        _add(
          patient,
          serviceById(serviceId),
          offset,
          visitType: first ? VisitType.firstVisit : VisitType.followUp,
          status: first || roll >= 11
              ? AppointmentStatus.completed
              : roll < 6
                  ? AppointmentStatus.noShow
                  : AppointmentStatus.cancelled,
          concern: _rng.pick(demoConcerns),
        );
      }
    }
  }

  /// A busier last week, so the revenue chart and weekly totals look real.
  void _addRecentWeek() {
    final cutoff = addDays(today, -8);
    final regulars = [
      for (var id = treatmentPlanSeeds.length + 1; id < firstNewPatientId; id++)
        if (_drafts.any(
          (d) => d.patient.id == id && d.dateTime.isBefore(cutoff),
        ))
          _patient(id),
    ];
    const services = [2, 2, 4, 4, 1, 3, 9, 8];
    for (var offset = -6; offset <= -1; offset++) {
      final day = addDays(today, offset);
      if (day.weekday == DateTime.sunday) {
        continue;
      }
      final count = (day.weekday == DateTime.saturday ? 2 : 3) + _rng.next(3);
      final used = <int>{};
      for (var i = 0; i < count; i++) {
        final patient = _rng.pick(regulars);
        if (!used.add(patient.id)) {
          continue;
        }
        _add(
          patient,
          serviceById(
            patient.ageOn(today) < 13 ? 10 : _rng.pick(services),
          ),
          offset,
          visitType: VisitType.followUp,
          status: _rng.next(100) < 8 ? AppointmentStatus.noShow : null,
          concern: _rng.pick(demoConcerns),
        );
      }
    }
  }

  void _addFuture() {
    for (final (id, offset) in [(26, 1), (27, 2), (28, 5)]) {
      _add(
        _patient(id),
        serviceById(1),
        offset,
        visitType: VisitType.firstVisit,
        concern: _rng.pick(demoConcerns),
      );
    }
    const futureServices = [1, 2, 2, 4, 3, 9, 4];
    final regulars = [
      for (var id = treatmentPlanSeeds.length + 1; id < firstNewPatientId; id++)
        _patient(id),
    ];
    for (var offset = 1; offset <= 14; offset++) {
      final day = addDays(today, offset);
      if (day.weekday == DateTime.sunday) {
        continue;
      }
      final count = 3 + _rng.next(4);
      final used = <int>{};
      for (var i = 0; i < count; i++) {
        final patient = _rng.pick(regulars);
        if (!used.add(patient.id)) {
          continue;
        }
        final isChild = patient.ageOn(today) < 13;
        _add(
          patient,
          serviceById(isChild ? 10 : _rng.pick(futureServices)),
          offset,
          visitType: VisitType.followUp,
          concern: _rng.pick(demoConcerns),
        );
      }
    }
  }

  int _invoiceAmount(_Draft draft) => draft.sitting == null
      ? draft.service.price
      : switch (draft.service.id) {
          5 => 2500,
          6 => 3500,
          7 => 15000,
          8 => 4500,
          _ => draft.service.price,
        };

  PaymentMethod _method(int amount) {
    final roll = _rng.next(100);
    if (roll < 45) return PaymentMethod.upi;
    if (roll < 68) return PaymentMethod.card;
    if (roll < 84) return PaymentMethod.cash;
    return amount >= 1000 ? PaymentMethod.insurance : PaymentMethod.upi;
  }

  DemoDataset _finish(List<TreatmentPlan> plans) {
    _drafts.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    final appointments = <Appointment>[];
    final invoices = <Invoice>[];
    final payments = <Payment>[];
    // The latest invoice of these patients is left unpaid or part-paid.
    final lastCompleted = <int, int>{};
    for (final (i, draft) in _drafts.indexed) {
      if (draft.status == AppointmentStatus.completed) {
        lastCompleted[draft.patient.id] = i;
      }
    }
    for (final (i, draft) in _drafts.indexed) {
      final appointment = Appointment(
        id: 'BS-${3001 + i}',
        patient: draft.patient,
        service: draft.service,
        dateTime: draft.dateTime,
        visitType: draft.visitType,
        status: draft.status,
        chair: 1 + (draft.dateTime.hour + draft.dateTime.day) % chairCount,
        concern: draft.concern,
        note: draft.note,
        sitting: draft.sitting,
        totalSittings: draft.totalSittings,
      );
      appointments.add(appointment);
      if (draft.status != AppointmentStatus.completed) {
        continue;
      }
      final amount = _invoiceAmount(draft);
      final invoice = Invoice(
        id: 'INV-${7001 + invoices.length}',
        appointmentId: appointment.id,
        patient: draft.patient,
        service: draft.service,
        date: dateOnly(draft.dateTime),
        amount: amount,
      );
      invoices.add(invoice);
      final isLast = lastCompleted[draft.patient.id] == i;
      final age = daysBetween(invoice.date, today);
      final roll = _rng.next(100);
      int paid;
      if (isLast && const [4, 22].contains(draft.patient.id)) {
        paid = amount ~/ 2 ~/ 100 * 100;
      } else if (isLast && draft.patient.id == 7) {
        paid = 0;
      } else if (age == 0 || (age > 30 ? roll < 94 : roll < 78)) {
        paid = amount;
      } else if (age > 30 || roll < 90) {
        paid = amount ~/ 2 ~/ 100 * 100;
      } else {
        paid = 0;
      }
      if (paid > 0) {
        payments.add(
          Payment(
            invoice: invoice,
            date: appointment.endTime,
            amount: paid,
            method: _method(amount),
          ),
        );
      }
    }
    return DemoDataset(
      appointments: appointments,
      invoices: invoices,
      payments: payments,
      plans: plans,
    );
  }
}
