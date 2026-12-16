import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/payment.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

typedef PaymentInput = ({int amount, PaymentMethod method});

/// Asks for the amount and method; returns null if dismissed.
Future<PaymentInput?> showRecordPaymentSheet(
  BuildContext context, {
  required Invoice invoice,
  required int balance,
}) {
  return showModalBottomSheet<PaymentInput>(
    context: context,
    isScrollControlled: true,
    builder: (context) =>
        _RecordPaymentSheet(invoice: invoice, balance: balance),
  );
}

class _RecordPaymentSheet extends StatefulWidget {
  const _RecordPaymentSheet({required this.invoice, required this.balance});

  final Invoice invoice;
  final int balance;

  @override
  State<_RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends State<_RecordPaymentSheet> {
  late final _amount = TextEditingController(text: '${widget.balance}');
  PaymentMethod _method = PaymentMethod.upi;

  int get _value => int.tryParse(_amount.text) ?? 0;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final valid = _value > 0 && _value <= widget.balance;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Record payment', style: context.text.titleLarge),
            const SizedBox(height: 2),
            Text(
              '${widget.invoice.patient.name} · ${widget.invoice.service.name}'
              ' · ${widget.invoice.id}',
              style: context.text.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: context.text.headlineSmall,
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixText: '₹ ',
                helperText: 'Balance ${formatInr(widget.balance)}',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Method', style: context.text.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                for (final (i, m) in PaymentMethod.values.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: m == _method,
                      child: GestureDetector(
                        onTap: () => setState(() => _method = m),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: m == _method
                                ? m.color.withValues(alpha: 0.14)
                                : palette.muted,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color:
                                  m == _method ? m.color : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(m.icon, color: m.color),
                              const SizedBox(height: 4),
                              Text(
                                m.label,
                                maxLines: 1,
                                overflow: TextOverflow.fade,
                                softWrap: false,
                                style: context.text.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: valid
                  ? () => Navigator.of(context)
                      .pop((amount: _value, method: _method))
                  : null,
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: Text('Record ${formatInr(_value)}'),
            ),
          ],
        ),
      ),
    );
  }
}
