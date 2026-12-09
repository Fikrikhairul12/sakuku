import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';
import '../models/money_transaction.dart';
import 'obligation_view.dart';
import 'transaction_form.dart';

const _green = Color(0xFF11594D);
const _gold = Color(0xFFF5B53B);
const _cream = Color(0xFFF8F5EB);
const _ink = Color(0xFF142420);

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  Future<void> _add(BuildContext context, TransactionKind kind) async {
    final dashboard = controller;
    final transaction = await showDialog<MoneyTransaction>(
      context: context,
      builder: (context) => TransactionForm(kind: kind),
    );
    if (transaction != null && context.mounted) {
      await dashboard.addTransaction(transaction);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final name = controller.name;
    return Obx(
      () => Scaffold(
        backgroundColor: _cream,
        appBar: AppBar(
          backgroundColor: _green,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
          title: const Text('SakuKu'),
          actions: [
            Obx(
              () => IconButton(
                onPressed: controller.signingOut ? null : controller.signOut,
                tooltip: 'Keluar',
                icon: const Icon(Icons.logout),
              ),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.selectedTab,
          onDestinationSelected: controller.selectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Beranda',
            ),
            NavigationDestination(icon: Icon(Icons.call_made), label: 'Utang'),
            NavigationDestination(
              icon: Icon(Icons.call_received),
              label: 'Piutang',
            ),
          ],
        ),
        body: switch (controller.selectedTab) {
          1 => ObligationView(
            key: const ValueKey('debt'),
            controller: controller,
            kind: TransactionKind.debt,
          ),
          2 => ObligationView(
            key: const ValueKey('receivable'),
            controller: controller,
            kind: TransactionKind.receivable,
          ),
          _ => _buildOverview(context, theme, name),
        },
      ),
    );
  }

  Widget _buildHistory(
    BuildContext context,
    List<MoneyTransaction> transactions,
  ) {
    final today = DateUtils.dateOnly(DateTime.now());
    final selectedMonth = controller.historyMonth;
    final months = <DateTime>{
      _monthOf(today),
      if (selectedMonth != null) selectedMonth,
      for (final transaction in transactions)
        if (transaction.createdAt case final date?) _monthOf(date),
    }.toList()..sort((first, second) => second.compareTo(first));
    final groups = <String, List<MoneyTransaction>>{};
    for (final transaction in transactions) {
      final date = transaction.createdAt;
      if (selectedMonth != null &&
          (date == null || _monthOf(date) != selectedMonth)) {
        continue;
      }
      groups.putIfAbsent(_historyGroup(date, today), () => []).add(transaction);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Riwayat transaksi',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width < 360 ? 120 : 148,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<DateTime>(
                  isExpanded: true,
                  isDense: true,
                  alignment: AlignmentDirectional.centerEnd,
                  style: Theme.of(context).textTheme.bodySmall,
                  iconSize: 18,
                  value: selectedMonth,
                  hint: const Text('Semua bulan'),
                  onChanged: controller.selectHistoryMonth,
                  items: [
                    const DropdownMenuItem(child: Text('Semua bulan')),
                    for (final month in months)
                      DropdownMenuItem(
                        value: month,
                        child: Text(
                          _monthLabel(month),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (groups.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                selectedMonth == null
                    ? 'Belum ada transaksi'
                    : 'Tidak ada transaksi di bulan ini',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        for (final group in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 0, 6),
            child: Text(
              group.key,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          for (final transaction in group.value)
            Card(
              color: Colors.white,
              child: ListTile(
                title: Text(transaction.description),
                subtitle: Text(
                  transaction.createdAt == null
                      ? transaction.kind.label
                      : '${transaction.kind.label} • ${transaction.createdAt!.day} ${_monthLabel(transaction.createdAt!)}',
                ),
                trailing: Text(
                  '${transaction.kind == TransactionKind.income ? '+' : '−'}${formatRupiah(transaction.amount)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: transaction.kind == TransactionKind.income
                        ? _green
                        : Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildOverview(
    BuildContext context,
    TextTheme theme,
    String name,
  ) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          children: [
            Text(
              name.isEmpty ? 'Selamat datang!' : 'Halo, $name!',
              style: theme.headlineSmall?.copyWith(
                color: _ink,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (controller.email.isNotEmpty) Text(controller.email),
            Obx(
              () => controller.error.isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          controller.error,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 24),
            Card(
              margin: EdgeInsets.zero,
              color: _green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: _gold,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Total saldo',
                      style: TextStyle(color: Colors.white),
                    ),
                    Obx(
                      () => Text(
                        controller.loading || controller.loadError.isNotEmpty
                            ? '—'
                            : formatRupiah(controller.balance),
                        style: theme.headlineLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Obx(() {
              final showTotals =
                  !controller.loading && controller.loadError.isEmpty;
              final canAdd = !controller.saving && !controller.signingOut;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final kind in [
                    TransactionKind.income,
                    TransactionKind.expense,
                  ])
                    _SummaryCard(
                      label: kind.label,
                      icon: kind == TransactionKind.income
                          ? Icons.south_west
                          : Icons.north_east,
                      amount: showTotals
                          ? formatRupiah(
                              kind == TransactionKind.income
                                  ? controller.income
                                  : controller.expenses,
                            )
                          : '—',
                      onAdd: canAdd ? () => _add(context, kind) : null,
                    ),
                ],
              );
            }),
            Obx(
              () => controller.saving
                  ? const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text('Menunggu Firestore menyimpan transaksi…'),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 28),
            Obx(() {
              if (controller.loading) return const LinearProgressIndicator();
              if (controller.loadError.isNotEmpty) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(controller.loadError),
                    TextButton(
                      onPressed: controller.watchTransactions,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                );
              }
              return _buildHistory(context, controller.transactions);
            }),
          ],
        ),
      ),
    ),
  );
}

const _monthNames = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

DateTime _monthOf(DateTime date) => DateTime(date.year, date.month);

String _monthLabel(DateTime date) =>
    '${_monthNames[date.month - 1]} ${date.year}';

String _historyGroup(DateTime? date, DateTime today) {
  if (date == null) return 'Tanggal tidak tersedia';
  final yesterday = DateTime(today.year, today.month, today.day - 1);
  final weekStart = DateTime(
    today.year,
    today.month,
    today.day - today.weekday + 1,
  );
  final previousWeek = DateTime(
    weekStart.year,
    weekStart.month,
    weekStart.day - 7,
  );
  final monthStart = _monthOf(today);
  final previousMonth = DateTime(today.year, today.month - 1);
  if (DateUtils.isSameDay(date, today)) return 'Hari ini';
  if (DateUtils.isSameDay(date, yesterday)) return 'Kemarin';
  if (date.isAfter(today)) return _monthLabel(date);
  if (!date.isBefore(weekStart)) return 'Minggu ini';
  if (!date.isBefore(previousWeek)) return 'Minggu lalu';
  if (!date.isBefore(monthStart)) return 'Bulan ini';
  if (!date.isBefore(previousMonth)) return 'Bulan lalu';
  return _monthLabel(date);
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.icon,
    required this.amount,
    required this.onAdd,
  });

  final String label;
  final IconData icon;
  final String amount;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: _green),
            const SizedBox(height: 8),
            Text(label),
            Text(amount, style: const TextStyle(fontWeight: FontWeight.w800)),
            TextButton(
              onPressed: onAdd,
              child: Text('Catat ${label.toLowerCase()}'),
            ),
          ],
        ),
      ),
    );
  }
}
