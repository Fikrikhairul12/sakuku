import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/money_transaction.dart';

class TransactionForm extends StatefulWidget {
  const TransactionForm({super.key, required this.kind});

  final TransactionKind kind;

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final _formKey = GlobalKey<FormState>();
  var _amount = 0;
  var _description = '';

  void _submit() {
    final form = _formKey.currentState!;
    if (!form.validate()) return;
    form.save();
    Navigator.of(context).pop(
      MoneyTransaction(
        kind: widget.kind,
        amount: _amount,
        description: _description,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text('Catat ${widget.kind.label.toLowerCase()}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(12),
              ],
              decoration: const InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final amount = int.tryParse(value ?? '');
                if (amount == null ||
                    amount < 1 ||
                    amount > maxTransactionAmount) {
                  return 'Masukkan nominal lebih dari Rp 0.';
                }
                return null;
              },
              onSaved: (value) => _amount = int.parse(value!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              maxLength: maxDescriptionLength,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Keterangan',
                hintText: widget.kind.hint,
                border: const OutlineInputBorder(),
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? 'Isi keterangan transaksi.'
                  : null,
              onSaved: (value) => _description = value!.trim(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }
}
