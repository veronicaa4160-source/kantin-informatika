import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/draft_pesanan.dart';
import 'package:kantin_informatika/halaman_riwayat_pesanan.dart';
import 'package:kantin_informatika/item_antrean.dart';
import 'package:kantin_informatika/sumber_lokal.dart';

class _SumberLokalPalsu extends SumberLokalMenu {
  @override
  Future<List<ItemAntrean>> ambilSemuaAntrean() async => [
    ItemAntrean(
      id: 1,
      kunciIdempoten: 'key',
      draft: DraftPesanan(
        namaPembeli: 'Salma',
        item: [ItemDraft(menuId: 1, porsi: 1)],
      ),
      percobaan: 0,
      dibuatPada: DateTime(2026, 12, 11, 16, 0, 46),
    ),
    ItemAntrean(
      id: 2,
      kunciIdempoten: 'key-2',
      draft: DraftPesanan(
        namaPembeli: 'Dewi',
        item: [ItemDraft(menuId: 2, porsi: 1)],
      ),
      percobaan: 1,
      dibuatPada: DateTime(2026, 12, 11, 16, 1),
      status: 'gagal',
      pesanGalat: 'Stok habis',
    ),
    ItemAntrean(
      id: 3,
      kunciIdempoten: 'key-3',
      draft: DraftPesanan(
        namaPembeli: 'Rani',
        item: [ItemDraft(menuId: 3, porsi: 1)],
      ),
      percobaan: 0,
      dibuatPada: DateTime(2026, 12, 11, 16, 2),
      status: 'terkirim',
      responsServer: {'id': 129},
    ),
  ];
}

void main() {
  testWidgets('menampilkan status dan keterangan pesanan lokal', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: HalamanRiwayatPesanan(lokal: _SumberLokalPalsu())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Salma'), findsOneWidget);
    expect(find.text('1 item'), findsNWidgets(3));
    expect(find.text('2026-12-11\n16:00:46'), findsOneWidget);
    expect(find.text('MENUNGGU TERKIRIM'), findsOneWidget);
    expect(find.text('GAGAL'), findsOneWidget);
    expect(find.text('TERKIRIM'), findsOneWidget);
    expect(
      find.text(
        'Pesanan tersimpan di perangkat dan belum dikonfirmasi server.',
      ),
      findsOneWidget,
    );
    expect(find.text('Alasan: Stok habis'), findsOneWidget);
    expect(find.text('ID server: 129'), findsOneWidget);
    expect(find.text('Pesan Ulang'), findsOneWidget);
  });
}
