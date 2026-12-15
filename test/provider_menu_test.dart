import 'package:flutter_test/flutter_test.dart';

import 'package:kantin_informatika/menu.dart';
import 'package:kantin_informatika/provider_menu.dart';
import 'package:kantin_informatika/layanan_api.dart';
import 'package:kantin_informatika/sumber_lokal.dart';

Menu buatMenu(int id, String nama) => Menu.fromJson({
  'id': id,
  'nama': nama,
  'harga': 15000,
  'kategori': 'makanan',
  'tersedia': true,
  'catatan': null,
});

class LayananApiPalsu extends LayananApi {
  LayananApiPalsu({this.serverGagal = false});

  final bool serverGagal;

  @override
  Future<List<Menu>> ambilMenu() async {
    if (serverGagal) {
      throw GagalJaringan('tes: server mati');
    }

    return [buatMenu(1, 'Nasi Goreng')];
  }
}

class SumberLokalPalsu extends SumberLokalMenu {
  List<Menu> simpanan = [buatMenu(2, 'Soto Ayam')];

  @override
  Future<void> simpanMenu(List<Menu> daftar) async {
    simpanan = daftar;
  }

  @override
  Future<List<Menu>> bacaMenu() async {
    return simpanan;
  }

  @override
  Future<DateTime?> waktuPembaruan() async {
    return DateTime(2026, 12, 9, 10, 35);
  }
}

void main() {
  test('server berhasil: menu terbaru yang tampil', () async {
    final lokal = SumberLokalPalsu();

    final prov = ProviderMenu(layanan: LayananApiPalsu(), lokal: lokal);

    await prov.muat();

    expect(prov.daftar.single.nama, 'Nasi Goreng');
    expect(prov.dariCache, isFalse);
    expect(prov.keadaan, KeadaanMuat.berhasil);

    prov.dispose();
  });

  test('server gagal: salinan lokal tetap tampil', () async {
    final prov = ProviderMenu(
      layanan: LayananApiPalsu(serverGagal: true),
      lokal: SumberLokalPalsu(),
    );

    await prov.muat();

    expect(prov.daftar.single.nama, 'Soto Ayam');
    expect(prov.dariCache, isTrue);
    expect(prov.keadaan, KeadaanMuat.berhasil);

    prov.dispose();
  });
}
