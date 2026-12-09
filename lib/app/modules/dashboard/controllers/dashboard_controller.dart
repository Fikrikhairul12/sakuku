import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';

import '../../../routes/app_pages.dart';
import '../models/money_transaction.dart';

const maxSettlementRecords = 10;

class DashboardController extends GetxController {
  final _auth = FirebaseAuth.instance;
  final _signingOut = false.obs;
  final _error = ''.obs;

  final _historyMonth = Rxn<DateTime>();

  DateTime? get historyMonth => _historyMonth.value;

  void selectHistoryMonth(DateTime? month) => _historyMonth.value = month;

  final _transactions = <MoneyTransaction>[].obs;
  final _loading = true.obs;
  final _loadError = ''.obs;
  final _saving = false.obs;
  final _selectedTab = 0.obs;
  late final CollectionReference<Map<String, dynamic>> _obligations;
  late final FirebaseFirestore _firestore;

  int get selectedTab => _selectedTab.value;

  void selectTab(int index) {
    if (index == selectedTab) return;
    _error.value = '';
    _selectedTab.value = index;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchObligations() => _obligations
      .orderBy('createdAt', descending: true)
      .snapshots(includeMetadataChanges: true);
  late final CollectionReference<Map<String, dynamic>> _collection;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  List<MoneyTransaction> get transactions =>
      _transactions.toList(growable: false);
  bool get loading => _loading.value;
  String get loadError => _loadError.value;
  bool get saving => _saving.value;
  int get income => _total(TransactionKind.income);
  int get expenses => _total(TransactionKind.expense);
  int get balance => income - expenses;

  int _total(TransactionKind kind) => _transactions
      .where((transaction) => transaction.kind == kind)
      .fold(0, (total, transaction) => total + transaction.amount);

  @override
  void onInit() {
    super.onInit();
    final user = _auth.currentUser;
    if (user == null) {
      _loading.value = false;
      _loadError.value = 'Masuk ulang untuk melihat transaksi.';
      return;
    }
    _firestore = FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'default',
    );
    final userDocument = _firestore.collection('users').doc(user.uid);
    _collection = userDocument.collection('transactions');
    _obligations = userDocument.collection('obligations');
    watchTransactions();
  }

  void watchTransactions() {
    if (_auth.currentUser == null) return;
    unawaited(_subscription?.cancel());
    _loading.value = true;
    _loadError.value = '';
    _subscription = _collection
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .listen(
          (snapshot) {
            _transactions.assignAll(
              snapshot.docs
                  .where((doc) => !doc.metadata.hasPendingWrites)
                  .map((doc) => MoneyTransaction.fromMap(doc.data()))
                  .whereType<MoneyTransaction>(),
            );
            _loading.value = false;
          },
          onError: (Object error) {
            _loading.value = false;
            _loadError.value = _transactionError(error);
          },
        );
  }

  Future<void> addTransaction(MoneyTransaction transaction) async {
    if (saving || signingOut || _auth.currentUser == null) return;
    _saving.value = true;
    _error.value = '';
    try {
      final collection = switch (transaction.kind) {
        TransactionKind.income || TransactionKind.expense => _collection,
        TransactionKind.debt || TransactionKind.receivable => _obligations,
      };
      await collection.add(transaction.toMap());
    } on FirebaseException catch (error) {
      if (!isClosed) _error.value = _transactionError(error);
    } finally {
      if (!isClosed) _saving.value = false;
    }
  }

  Future<bool> settleObligations(Map<String, MoneyTransaction> records) async {
    if (saving ||
        signingOut ||
        _auth.currentUser == null ||
        records.isEmpty ||
        records.length > maxSettlementRecords) {
      return false;
    }

    _saving.value = true;
    _error.value = '';
    try {
      final batch = _firestore.batch();
      for (final entry in records.entries) {
        final record = entry.value;
        final isDebt = record.kind == TransactionKind.debt;
        final transaction = MoneyTransaction(
          kind: isDebt ? TransactionKind.expense : TransactionKind.income,
          amount: record.amount,
          description:
              '${isDebt ? 'Bayar utang' : 'Dibayar piutang'} (${record.description})',
        );
        batch.update(_obligations.doc(entry.key), {
          'settledAt': FieldValue.serverTimestamp(),
        });
        batch.set(_collection.doc('settlement_${entry.key}'), {
          ...transaction.toMap(),
          'obligationId': entry.key,
        });
      }
      await batch.commit();
      return true;
    } on FirebaseException catch (error) {
      if (!isClosed) {
        _error.value = error.code == 'permission-denied'
            ? 'Pelunasan ditolak. Cek apakah catatan sudah lunas, lalu coba lagi.'
            : _transactionError(error);
      }
      return false;
    } finally {
      if (!isClosed) _saving.value = false;
    }
  }

  String _transactionError(Object error) {
    if (error is FirebaseException && error.code == 'permission-denied') {
      return 'Akses transaksi ditolak. Cek aturan akses Firestore.';
    }
    return 'Transaksi tidak bisa diproses. Cek koneksi dan coba lagi.';
  }

  @override
  void onClose() {
    unawaited(_subscription?.cancel());
    super.onClose();
  }

  bool get signingOut => _signingOut.value;
  String get error => _error.value;
  String get email => _auth.currentUser?.email ?? '';
  String get name => _auth.currentUser?.displayName?.trim() ?? '';

  Future<void> signOut() async {
    if (signingOut) return;
    _signingOut.value = true;
    _error.value = '';
    try {
      await _auth.signOut();
      if (!isClosed) Get.offAllNamed<void>(Routes.HOME);
    } on FirebaseAuthException {
      if (!isClosed) _error.value = 'Gagal keluar. Coba lagi.';
    } finally {
      if (!isClosed) _signingOut.value = false;
    }
  }
}
