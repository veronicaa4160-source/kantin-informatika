import 'layanan_api.dart';
import 'sumber_lokal.dart';

class Ringkasan {
  const Ringkasan({this.terkirim = 0, this.gagal = 0, this.ditunda = 0});

  const Ringkasan.kosong() : terkirim = 0, gagal = 0, ditunda = 0;

  final int terkirim;
  final int gagal;
  final int ditunda;
}

class PengirimAntrean {
  PengirimAntrean({required this.layanan, required this.lokal});

  final LayananApi layanan;
  final SumberLokalMenu lokal;
  bool _sedangJalan = false;

  bool get sedangJalan => _sedangJalan;

  Future<Ringkasan> jalankan() async {
    if (_sedangJalan) return const Ringkasan.kosong();

    _sedangJalan = true;
    try {
      final antrean = await lokal.ambilAntreanMenunggu();
      var terkirim = 0;
      var gagal = 0;
      var ditunda = 0;

      for (var indeks = 0; indeks < antrean.length; indeks++) {
        final item = antrean[indeks];
        try {
          final pesanan = await layanan.kirimPesanan(
            item.draft,
            kunciIdempoten: item.kunciIdempoten,
          );
          await lokal.tandaiTerkirim(item.id, responsServer: pesanan.data);
          terkirim++;
        } on GagalJaringan catch (e) {
          await _tunda(item.id, e.pesan);
          ditunda += antrean.length - indeks;
          break;
        } on GagalServer catch (e) {
          await _tunda(item.id, e.toString());
          ditunda += antrean.length - indeks;
          break;
        } on GagalValidasi catch (e) {
          await lokal.tandaiGagal(item.id, _pesanValidasi(e));
          gagal++;
        } on GagalKonflik catch (e) {
          await lokal.tandaiGagal(item.id, e.pesan);
          gagal++;
        } on GagalApi catch (e) {
          await lokal.tandaiGagal(item.id, e.pesan);
          gagal++;
        }
      }

      return Ringkasan(terkirim: terkirim, gagal: gagal, ditunda: ditunda);
    } finally {
      _sedangJalan = false;
    }
  }

  Future<void> _tunda(int id, String pesan) async {
    await lokal.naikkanPercobaan(id);
    await lokal.catatGangguanSementara(id, pesan);
  }

  String _pesanValidasi(GagalValidasi error) {
    final pesan = error.errors.values.expand((daftar) => daftar).join('\n');
    return pesan.isEmpty ? error.pesan : pesan;
  }
}
