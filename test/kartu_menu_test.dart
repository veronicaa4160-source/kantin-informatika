import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/menu.dart';
import 'package:kantin_informatika/kartu_menu.dart';

final menuContoh = Menu.fromJson({
  'id': 1,
  'nama': 'Nasi Goreng',
  'harga': 15000,
  'kategori': 'makanan',
  'tersedia': true,
  'catatan': null,
});

void main() {
  testWidgets('KartuMenu menampilkan nama dan harga', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: KartuMenu(menu: menuContoh)),
      ),
    );

    expect(find.text('Nasi Goreng'), findsOneWidget);
    expect(find.text('Rp15000'), findsOneWidget);
  });
}
