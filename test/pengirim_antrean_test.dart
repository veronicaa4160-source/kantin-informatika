import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/draft_pesanan.dart';
import 'package:kantin_informatika/item_antrean.dart';
import 'package:kantin_informatika/layanan_api.dart';
import 'package:kantin_informatika/pengirim_antrean.dart';
import 'package:kantin_informatika/sumber_lokal.dart';

class _LayananPalsu extends LayananApi {
  _LayananPalsu(this.kirim);

  final Future<Pesanan> Function(
    DraftPesanan draft, {
    required String kunciIdempoten,
  })
  kirim;
  final List<String> kunciTerkirim = [];

  @override
  Future<Pesanan> kirimPesanan(
    DraftPesanan draft, {
    required String kunciIdempoten,
  }) {
    kunciTerkirim.add(kunciIdempoten);
    return kirim(draft, kunciIdempoten: kunciIdempoten);
  }
}

class _SumberLokalPalsu extends SumberLokalMenu {
  _SumberLokalPalsu(this.antrean);

  final List<ItemAntrean> antrean;
  final Map<int, int> percobaan = {};
  final Map<int, String> gangguan = {};

  @override
  Future<List<ItemAntrean>> ambilAntreanMenunggu() async =>
      antrean.where((item) => item.status == 'menunggu').toList();

  @override
  Future<void> tandaiTerkirim(
    int id, {
    required Map<String, dynamic> responsServer,
  }) async {
    final indeks = antrean.indexWhere((item) => item.id == id);
    final item = antrean[indeks];
    antrean[indeks] = ItemAntrean(
      id: item.id,
      kunciIdempoten: item.kunciIdempoten,
      draft: item.draft,
      percobaan: item.percobaan,
      dibuatPada: item.dibuatPada,
      status: 'terkirim',
      responsServer: responsServer,
    );
  }

  @override
  Future<void> tandaiGagal(int id, String pesan) async {
    final indeks = antrean.indexWhere((item) => item.id == id);
    final item = antrean[indeks];
    antrean[indeks] = ItemAntrean(
      id: item.id,
      kunciIdempoten: item.kunciIdempoten,
      draft: item.draft,
      percobaan: item.percobaan,
      dibuatPada: item.dibuatPada,
      status: 'gagal',
      pesanGalat: pesan,
    );
  }

  @override
  Future<void> naikkanPercobaan(int id) async {
    percobaan.update(id, (jumlah) => jumlah + 1, ifAbsent: () => 1);
  }

  @override
  Future<void> catatGangguanSementara(int id, String pesan) async {
    gangguan[id] = pesan;
  }
}

ItemAntrean _item(int id) => ItemAntrean(
  id: id,
  kunciIdempoten: 'stored-key-$id',
  draft: DraftPesanan(
    namaPembeli: 'Pembeli $id',
    item: [ItemDraft(menuId: id, porsi: 1)],
  ),
  percobaan: 0,
  dibuatPada: DateTime(2026, 12, 13),
);

void main() {
  test(
    'pakai kunci tersimpan dan mempertahankan status pending saat offline',
    () async {
      final lokal = _SumberLokalPalsu([_item(1), _item(2)]);
      final layanan = _LayananPalsu((draft, {required kunciIdempoten}) async {
        throw GagalJaringan('offline');
      });
      final pengirim = PengirimAntrean(layanan: layanan, lokal: lokal);

      final hasil = await pengirim.jalankan();

      expect(layanan.kunciTerkirim, ['stored-key-1']);
      expect(hasil.ditunda, 2);
      expect(hasil.gagal, 0);
      expect(lokal.antrean.every((item) => item.status == 'menunggu'), isTrue);
      expect(lokal.percobaan[1], 1);
    },
  );

  for (final kode in [404, 500]) {
    test('HTTP $kode ditunda dan alasannya disimpan', () async {
      final lokal = _SumberLokalPalsu([_item(1), _item(2)]);
      final layanan = _LayananPalsu((draft, {required kunciIdempoten}) async {
        throw GagalServer(kode, 'endpoint/server bermasalah');
      });
      final pengirim = PengirimAntrean(layanan: layanan, lokal: lokal);

      final hasil = await pengirim.jalankan();

      expect(hasil.ditunda, 2);
      expect(hasil.gagal, 0);
      expect(layanan.kunciTerkirim, ['stored-key-1']);
      expect(lokal.antrean.first.status, 'menunggu');
      expect(lokal.percobaan[1], 1);
      expect(lokal.gangguan[1], 'Server $kode: endpoint/server bermasalah');
    });
  }

  test(
    'tandai validasi gagal dan simpan respons server untuk yang sukses',
    () async {
      final lokal = _SumberLokalPalsu([_item(1), _item(2)]);
      final layanan = _LayananPalsu((draft, {required kunciIdempoten}) async {
        if (draft.namaPembeli == 'Pembeli 1') {
          throw GagalValidasi({
            'item': ['Stok habis'],
          });
        }
        return Pesanan.fromJson({'id': 42});
      });
      final pengirim = PengirimAntrean(layanan: layanan, lokal: lokal);

      final hasil = await pengirim.jalankan();

      expect(hasil.gagal, 1);
      expect(hasil.terkirim, 1);
      expect(lokal.antrean[0].status, 'gagal');
      expect(lokal.antrean[0].pesanGalat, 'Stok habis');
      expect(lokal.antrean[1].status, 'terkirim');
      expect(lokal.antrean[1].responsServer, {'id': 42});
      expect(layanan.kunciTerkirim, ['stored-key-1', 'stored-key-2']);
    },
  );

  test('tandai konflik sebagai gagal dengan pesan server', () async {
    final lokal = _SumberLokalPalsu([_item(1)]);
    final layanan = _LayananPalsu((draft, {required kunciIdempoten}) async {
      throw GagalKonflik('Stok berubah');
    });
    final pengirim = PengirimAntrean(layanan: layanan, lokal: lokal);

    final hasil = await pengirim.jalankan();

    expect(hasil.gagal, 1);
    expect(lokal.antrean.single.status, 'gagal');
    expect(lokal.antrean.single.pesanGalat, 'Stok berubah');
  });

  test(
    'menolak putaran kedua saat pengiriman pertama masih berjalan',
    () async {
      final selesai = Completer<Pesanan>();
      final lokal = _SumberLokalPalsu([_item(1)]);
      var jumlahKirim = 0;
      final layanan = _LayananPalsu((draft, {required kunciIdempoten}) {
        jumlahKirim++;
        return selesai.future;
      });
      final pengirim = PengirimAntrean(layanan: layanan, lokal: lokal);

      final putaranPertama = pengirim.jalankan();
      await Future<void>.delayed(Duration.zero);
      final putaranKedua = await pengirim.jalankan();

      expect(putaranKedua.terkirim, 0);
      expect(jumlahKirim, 1);

      selesai.complete(Pesanan.fromJson({'id': 55}));
      await putaranPertama;
    },
  );
}
