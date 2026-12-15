import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/draft_pesanan.dart';
import 'package:kantin_informatika/layanan_api.dart';
import 'package:kantin_informatika/repositori_pesanan_api.dart';
import 'package:kantin_informatika/sumber_lokal.dart';

typedef PengirimPesanan = Future<Pesanan> Function(
  DraftPesanan draft, {
  required String kunciIdempoten,
});

class _LayananPalsu extends LayananApi {
  _LayananPalsu(this._kirim);

  final PengirimPesanan _kirim;

  @override
  Future<Pesanan> kirimPesanan(
    DraftPesanan draft, {
    required String kunciIdempoten,
  }) {
    return _kirim(draft, kunciIdempoten: kunciIdempoten);
  }
}

class _SumberLokalPalsu extends SumberLokalMenu {
  int jumlahAntrean = 0;

  @override
  Future<void> antrekan({
    required String kunci,
    required DraftPesanan draft,
  }) async {
    jumlahAntrean++;
  }
}

DraftPesanan _draft() =>
    DraftPesanan(namaPembeli: 'Salma', item: [ItemDraft(menuId: 1, porsi: 1)]);

void main() {
  test('hanya GagalJaringan yang menyimpan pesanan ke antrean', () async {
    final lokal = _SumberLokalPalsu();
    final repositori = RepositoriPesananApi(
      layanan: _LayananPalsu((draft, {required kunciIdempoten}) {
        throw GagalJaringan('offline');
      }),
      lokal: lokal,
    );

    final hasil = await repositori.buatPesanan(_draft());

    expect(hasil.diantrekan, isTrue);
    expect(hasil.pesanan, isNull);
    expect(lokal.jumlahAntrean, 1);
  });

  test('validasi gagal tidak menyimpan pesanan ke antrean', () async {
    final lokal = _SumberLokalPalsu();
    final repositori = RepositoriPesananApi(
      layanan: _LayananPalsu((draft, {required kunciIdempoten}) async {
        throw GagalValidasi({
          'nama_pembeli': ['Nama wajib diisi'],
        });
      }),
      lokal: lokal,
    );

    await expectLater(
      repositori.buatPesanan(_draft()),
      throwsA(isA<GagalValidasi>()),
    );
    expect(lokal.jumlahAntrean, 0);
  });

  for (final kode in [404, 500]) {
    test('HTTP $kode tidak menyimpan pesanan ke antrean', () async {
      final lokal = _SumberLokalPalsu();
      final repositori = RepositoriPesananApi(
        layanan: _LayananPalsu((draft, {required kunciIdempoten}) async {
          throw GagalServer(kode, 'server error');
        }),
        lokal: lokal,
      );

      await expectLater(
        repositori.buatPesanan(_draft()),
        throwsA(isA<GagalServer>()),
      );
      expect(lokal.jumlahAntrean, 0);
    });
  }
}
