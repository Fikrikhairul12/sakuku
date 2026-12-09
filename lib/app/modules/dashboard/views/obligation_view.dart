import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';
import '../models/money_transaction.dart';
import 'transaction_form.dart';

class ObligationView extends StatefulWidget {
  const ObligationView({
    super.key,
    required this.controller,
    required this.kind,
  });

  final DashboardController controller;
  final TransactionKind kind;

  @override
  State<ObligationView> createState() => _ObligationViewState();
}

class _ObligationViewState extends State<ObligationView> {
  late Stream<QuerySnapshot<Map<String, dynamic>>> _records;
  final _selectedIds = <String>{};

  String get _action =>
      widget.kind == TransactionKind.debt ? 'Bayar' : 'Dibayar';

  Future<void> _confirm(Map<String, MoneyTransaction> records) async {
    final total = records.values.fold<int>(
      0,
      (subtotal, record) => subtotal + record.amount,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Konfirmasi ${_action.toLowerCase()} ${widget.kind.label.toLowerCase()}',
        ),
        content: Text(
          '${records.length} catatan • Total ${formatRupiah(total)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_action),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final saved = await widget.controller.settleObligations(records);
    if (saved && mounted) {
      setState(() => _selectedIds.removeAll(records.keys));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pelunasan tercatat di Beranda.')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _records = widget.controller.watchObligations();
  }

  Future<void> _add() async {
    final record = await showDialog<MoneyTransaction>(
      context: context,
      builder: (context) => TransactionForm(kind: widget.kind),
    );
    if (record != null && mounted) {
      await widget.controller.addTransaction(record);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.kind.label;
    final titleStyle = Theme.of(context).textTheme.headlineSmall;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _records,
            builder: (context, snapshot) {
              final records = [
                for (final doc
                    in snapshot.data?.docs ??
                        <QueryDocumentSnapshot<Map<String, dynamic>>>[])
                  if (!doc.metadata.hasPendingWrites)
                    if (MoneyTransaction.fromMap(doc.data()) case final record?
                        when record.kind == widget.kind)
                      (
                        id: doc.id,
                        record: record,
                        settled: doc.data()['settledAt'] != null,
                      ),
              ];
              final openRecords = records.where((item) => !item.settled);
              final selected = {
                for (final item in openRecords)
                  if (_selectedIds.contains(item.id)) item.id: item.record,
              };
              final total = openRecords.fold<int>(
                0,
                (subtotal, item) => subtotal + item.record.amount,
              );
              return Column(
                children: [
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                          sliver: SliverList.list(
                            children: [
                              Text(
                                'Catatan ${label.toLowerCase()}',
                                style: titleStyle,
                              ),
                              const SizedBox(height: 12),
                              if (snapshot.hasData && !snapshot.hasError)
                                Text(
                                  'Total ${label.toLowerCase()} • ${formatRupiah(total)}',
                                ),
                              const SizedBox(height: 16),
                              Obx(() {
                                final controller = widget.controller;
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    FilledButton.icon(
                                      onPressed:
                                          controller.saving ||
                                              controller.signingOut
                                          ? null
                                          : _add,
                                      icon: const Icon(Icons.add),
                                      label: Text(
                                        'Catat ${label.toLowerCase()}',
                                      ),
                                    ),
                                    if (controller.saving)
                                      const Padding(
                                        padding: EdgeInsets.only(top: 8),
                                        child: Text(
                                          'Menunggu konfirmasi Firestore…',
                                        ),
                                      ),
                                    if (controller.error.isNotEmpty)
                                      Text(controller.error),
                                  ],
                                );
                              }),
                              const SizedBox(height: 20),
                              if (snapshot.hasError) ...[
                                const Text('Catatan belum bisa dimuat.'),
                                TextButton(
                                  onPressed: () => setState(() {
                                    _records = widget.controller
                                        .watchObligations();
                                  }),
                                  child: const Text('Coba lagi'),
                                ),
                              ] else if (!snapshot.hasData)
                                const LinearProgressIndicator()
                              else if (records.isEmpty)
                                Text(
                                  'Belum ada catatan ${label.toLowerCase()}.',
                                ),
                            ],
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                          sliver: SliverList.builder(
                            itemCount: records.length,
                            itemBuilder: (context, index) {
                              final item = records[index];
                              return Card(
                                child: Obx(() {
                                  final busy =
                                      widget.controller.saving ||
                                      widget.controller.signingOut;
                                  final checked =
                                      item.settled ||
                                      selected.containsKey(item.id);
                                  return CheckboxListTile(
                                    value: checked,
                                    onChanged:
                                        item.settled ||
                                            busy ||
                                            (!checked &&
                                                selected.length >=
                                                    maxSettlementRecords)
                                        ? null
                                        : (value) => setState(() {
                                            if (value == true) {
                                              _selectedIds.add(item.id);
                                            } else {
                                              _selectedIds.remove(item.id);
                                            }
                                          }),
                                    title: Text(item.record.description),
                                    subtitle: Text(
                                      item.settled
                                          ? '${formatRupiah(item.record.amount)} • Lunas'
                                          : formatRupiah(item.record.amount),
                                    ),
                                  );
                                }),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                    child: Obx(() {
                      final busy =
                          widget.controller.saving ||
                          widget.controller.signingOut;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (selected.length == maxSettlementRecords)
                            const Text(
                              'Maksimal 10 catatan sekali konfirmasi.',
                            ),
                          FilledButton(
                            onPressed:
                                busy || selected.isEmpty || snapshot.hasError
                                ? null
                                : () => _confirm(selected),
                            child: Text(
                              selected.isEmpty
                                  ? _action
                                  : '$_action (${selected.length})',
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
