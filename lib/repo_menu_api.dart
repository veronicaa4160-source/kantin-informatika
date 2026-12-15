import 'sumber_lokal.dart';
import 'layanan_api.dart';
import 'hasil_menu.dart';
import 'repo_menu.dart';

class RepositoriMenuApi implements RepositoriMenu {
  RepositoriMenuApi({
    required LayananApi layanan,
    required SumberLokalMenu lokal,
  }) : _layanan = layanan,
       _lokal = lokal;

  final LayananApi _layanan;
  final SumberLokalMenu _lokal;

  @override
  Future<HasilMenu> ambilMenu() async {
    try {
      // Coba ambil data terbaru dari server.
      final daftar = await _layanan.ambilMenu();

      // Simpan data server ke penyimpanan lokal.
      await _lokal.simpanMenu(daftar);

      return HasilMenu(daftar: daftar, dariCache: false);
    } on GagalJaringan {
      // Jika internet mati, ambil data dari penyimpanan lokal.
      final cadangan = await _lokal.bacaMenu();

      if (cadangan.isEmpty) {
        rethrow;
      }

      return HasilMenu(
        daftar: cadangan,
        dariCache: true,
        diperbaruiPada: await _lokal.waktuPembaruan(),
      );
    }
  }

  @override
  Stream<HasilMenu> pantauMenu() async* {
    final simpanan = await _lokal.bacaMenu();

    if (simpanan.isNotEmpty) {
      yield HasilMenu(
        daftar: simpanan,
        dariCache: true,
        diperbaruiPada: await _lokal.waktuPembaruan(),
      );
    }

    try {
      final segar = await _layanan.ambilMenu();

      await _lokal.simpanMenu(segar);

      yield HasilMenu(daftar: segar, dariCache: false);
    } on GagalJaringan {
      if (simpanan.isEmpty) {
        rethrow;
      }
    }
  }
}
