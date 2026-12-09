import 'package:cloud_firestore/cloud_firestore.dart';

const maxTransactionAmount = 999999999999;
const maxDescriptionLength = 160;

enum TransactionKind {
  income('Uang masuk', 'Contoh: Gaji atau jualan'),
  expense('Uang keluar', 'Contoh: Makan atau belanja'),
  debt('Utang', 'Contoh: Pinjam dari Rani untuk bayar kos'),
  receivable('Piutang', 'Contoh: Dimas pinjam untuk beli buku');

  const TransactionKind(this.label, this.hint);

  final String label;
  final String hint;
}

class MoneyTransaction {
  const MoneyTransaction({
    required this.kind,
    required this.amount,
    required this.description,
    this.createdAt,
  });

  final TransactionKind kind;
  final int amount;
  final String description;
  final DateTime? createdAt;

  static MoneyTransaction? fromMap(Map<String, dynamic> data) {
    final kind = switch (data['kind']) {
      'income' => TransactionKind.income,
      'expense' => TransactionKind.expense,
      'debt' => TransactionKind.debt,
      'receivable' => TransactionKind.receivable,
      _ => null,
    };
    final amount = data['amount'];
    final description = data['description'];
    final timestamp = data['createdAt'];
    if (kind == null ||
        amount is! int ||
        amount <= 0 ||
        description is! String ||
        description.trim().isEmpty) {
      return null;
    }
    return MoneyTransaction(
      kind: kind,
      amount: amount,
      description: description,
      createdAt: timestamp is Timestamp ? timestamp.toDate().toLocal() : null,
    );
  }

  Map<String, Object> toMap() => {
    'kind': kind.name,
    'amount': amount,
    'description': description,
    'createdAt': FieldValue.serverTimestamp(),
  };
}

String formatRupiah(int amount) {
  final digits = amount.abs().toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '${amount < 0 ? '-' : ''}Rp $grouped';
}
