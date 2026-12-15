import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/logika/hitung.dart';

void main() {
  const isi = [
    ItemPesanan('Nasi Goreng', 15000, 2),
    ItemPesanan('Es Teh', 4000, 1),
  ];

  group('hitungTotal', () {
    test('2 nasi goreng + 1 es teh = 34.000', () {
      expect(hitungTotal(isi), 34000);
    });

    test('ongkir ikut dijumlahkan', () {
      expect(hitungTotal(isi, ongkir: 5000), 39000);
    });

    test('keranjang kosong bernilai 0', () {
      expect(hitungTotal([]), 0);
    });
  });
}
