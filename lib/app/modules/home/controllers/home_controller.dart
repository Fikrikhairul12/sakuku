import 'package:get/get.dart';

class HomeController extends GetxController {
  final _activePage = 0.obs;

  static const slides = [
    (
      title: 'Atur uang harian jadi lebih mudah.',
      description: 'Catat pemasukan dan pengeluaran, bagi anggaran, lalu capai target tabunganmu.',
    ),
    (
      title: 'Pahami ke mana uangmu pergi.',
      description: 'Lihat pemasukan dan pengeluaran supaya lebih mudah mengatur anggaran harian.',
    ),
    (
      title: 'Selangkah lebih dekat ke targetmu.',
      description: 'Tentukan tujuan tabungan dan pantau perkembangannya dari hari ke hari.',
    ),
  ];

  int get activePage => _activePage.value;

  void selectPage(int index) => _activePage.value = index;
}
