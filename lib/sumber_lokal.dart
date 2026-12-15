import 'dart:convert';

import 'draft_pesanan.dart';
import 'menu.dart';
import 'basis_lokal.dart';
import 'item_antrean.dart';

class SumberLokalMenu {
  // Menyimpan daftar menu dari server ke database lokal.
  Future<void> simpanMenu(List<Menu> daftar) async {
    final db = await BasisDataLokal.buka();
    final waktu = DateTime.now().millisecondsSinceEpoch;

    final batch = db.batch();

    batch.delete('menu');

    for (final m in daftar) {
      batch.insert('menu', {
        'id': m.id,
        'nama': m.nama,
        'harga': m.harga,
        'kategori': m.kategori,
        'tersedia': m.tersedia ? 1 : 0,
        'catatan': m.catatan,
        'diperbarui_pada': waktu,
      });
    }

    await batch.commit(noResult: true);
  }

  // Membaca daftar menu dari database lokal.
  Future<List<Menu>> bacaMenu() async {
    final db = await BasisDataLokal.buka();

    final baris = await db.query('menu', orderBy: 'kategori, nama');

    return baris.map(_dariBaris).toList();
  }

  // Membaca waktu terakhir menu diperbarui.
  Future<DateTime?> waktuPembaruan() async {
    final db = await BasisDataLokal.buka();

    final hasil = await db.query(
      'menu',
      columns: ['diperbarui_pada'],
      limit: 1,
    );

    if (hasil.isEmpty) return null;

    return DateTime.fromMillisecondsSinceEpoch(
      hasil.first['diperbarui_pada'] as int,
    );
  }

  // Menyimpan pesanan ke antrean ketika internet mati.
  Future<void> antrekan({
    required String kunci,
    required DraftPesanan draft,
  }) async {
    final db = await BasisDataLokal.buka();

    await db.insert('antrean_pesanan', {
      'kunci_idempoten': kunci,
      'muatan': jsonEncode(draft.toJson()),
      'status': 'menunggu',
      'percobaan': 0,
      'dibuat_pada': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<ItemAntrean>> ambilAntreanMenunggu() async {
    final db = await BasisDataLokal.buka();
    final baris = await db.query(
      'antrean_pesanan',
      where: 'status = ?',
      whereArgs: ['menunggu'],
      orderBy: 'dibuat_pada ASC, id ASC',
    );
    return baris.map(ItemAntrean.dariBaris).toList();
  }

  Future<List<ItemAntrean>> ambilSemuaAntrean() async {
    final db = await BasisDataLokal.buka();
    final baris = await db.query(
      'antrean_pesanan',
      orderBy: 'dibuat_pada ASC, id ASC',
    );
    return baris.map(ItemAntrean.dariBaris).toList();
  }

  Future<void> tandaiTerkirim(
    int id, {
    required Map<String, dynamic> responsServer,
  }) => _ubah(id, {
    'status': 'terkirim',
    'pesan_galat': null,
    'respons_server': jsonEncode(responsServer),
  });

  Future<void> tandaiGagal(int id, String pesan) =>
      _ubah(id, {'status': 'gagal', 'pesan_galat': pesan});

  Future<void> catatGangguanSementara(int id, String pesan) =>
      _ubah(id, {'pesan_galat': pesan});

  Future<void> naikkanPercobaan(int id) async {
    final db = await BasisDataLokal.buka();
    await db.rawUpdate(
      'UPDATE antrean_pesanan '
      'SET percobaan = percobaan + 1 WHERE id = ?',
      [id],
    );
  }

  Future<void> _ubah(int id, Map<String, Object?> nilai) async {
    final db = await BasisDataLokal.buka();
    await db.update('antrean_pesanan', nilai, where: 'id = ?', whereArgs: [id]);
  }

  // Mengubah data database menjadi objek Menu.
  Menu _dariBaris(Map<String, Object?> b) => Menu(
    id: b['id'] as int,
    nama: b['nama'] as String,
    harga: b['harga'] as int,
    kategori: b['kategori'] as String,
    tersedia: (b['tersedia'] as int) == 1,
    catatan: b['catatan'] as String?,
  );
}
