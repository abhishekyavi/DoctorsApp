import 'package:material_ui/material_ui.dart';

import 'dental_service.dart';
import 'patient.dart';

enum PaymentMethod {
  upi('UPI', Icons.qr_code_2_rounded, Color(0xFF2B7DE9)),
  card('Card', Icons.credit_card_rounded, Color(0xFF7C5CFF)),
  cash('Cash', Icons.payments_outlined, Color(0xFF2EC4B6)),
  insurance('Insurance', Icons.verified_user_outlined, Color(0xFFF4A261));

  const PaymentMethod(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

enum InvoiceStatus {
  paid('Paid'),
  partial('Partially paid'),
  due('Due');

  const InvoiceStatus(this.label);

  final String label;
}

/// A bill raised for one completed appointment.
class Invoice {
  const Invoice({
    required this.id,
    required this.appointmentId,
    required this.patient,
    required this.service,
    required this.date,
    required this.amount,
  });

  final String id;
  final String appointmentId;
  final Patient patient;
  final DentalService service;
  final DateTime date;
  final int amount;
}

/// Money received against an invoice.
class Payment {
  const Payment({
    required this.invoice,
    required this.date,
    required this.amount,
    required this.method,
  });

  final Invoice invoice;
  final DateTime date;
  final int amount;
  final PaymentMethod method;
}
