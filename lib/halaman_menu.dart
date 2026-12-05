
import 'package:flutter/material.dart';

import 'menu.dart';
import 'kartu_menu.dart';
import 'halaman_rinci_menu.dart';
import 'layanan_api.dart';

enum KeadaanMuat { awal, memuat, berhasil, gagal }

class HalamanMenu extends StatefulWidget {
  const HalamanMenu({super.key});

  @override
  State<HalamanMenu> createState() => _HalamanMenuState();
}

class _HalamanMenuState extends State<HalamanMenu> {
  KeadaanMuat _keadaan = KeadaanMuat.awal;
  List<Menu> _daftar = const [];
  String? _pesanGalat;

  String _kategoriTerpilih = 'semua';
  bool _tampilanGrid = false;

  late final TextEditingController _kataKunci;

  @override
  void initState() {
    super.initState();
    _kataKunci = TextEditingController();
    _muat();
  }

  @override
  void dispose() {
    _kataKunci.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    setState(() {
      _keadaan = KeadaanMuat.memuat;
      _pesanGalat = null;
    });

    try {
      final hasil = await LayananApi().ambilMenu();

      if (!mounted) return;

      setState(() {
        _daftar = hasil;
        _keadaan = KeadaanMuat.berhasil;
      });
    } on GagalJaringan catch (e) {
      _tandaiGagal(e.pesan);
    } on GagalKonflik catch (e) {
      _tandaiGagal(e.pesan);
    } on GagalServer catch (e) {
      _tandaiGagal(
        'Ada gangguan di server kami (${e.statusCode})',
      );
    } on GagalValidasi catch (e) {
      _tandaiGagal('Validasi gagal: ${e.errors}');
    } catch (e) {
      _tandaiGagal('Terjadi kesalahan: $e');
    }
  }

  void _tandaiGagal(String pesan) {
    if (!mounted) return;

    setState(() {
      _keadaan = KeadaanMuat.gagal;
      _pesanGalat = pesan;
    });
  }

  List<Menu> get menuTersaring {
    final kunci = _kataKunci.text.toLowerCase().trim();

    var hasil = _daftar.where((menu) {
      return menu.nama.toLowerCase().contains(kunci) ||
          menu.kategori.toLowerCase().contains(kunci);
    }).toList();

    if (_kategoriTerpilih != 'semua') {
      hasil = hasil.where((menu) {
        return menu.kategori.toLowerCase() == _kategoriTerpilih;
      }).toList();
    }

    return hasil;
  }

  void _bukaRinciMenu(Menu menu) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => HalamanRinciMenu(menu: menu),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuTersedia = _daftar.where((menu) => menu.tersedia).toList();

    final jumlahMenuTersedia = menuTersedia.length;

    final totalHarga = menuTersedia.fold<int>(
      0,
      (total, menu) => total + menu.harga,
    );

    final hasil = menuTersaring;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Kantin'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: _tampilanGrid
                ? 'Tampilkan daftar'
                : 'Tampilkan petak',
            icon: Icon(
              _tampilanGrid ? Icons.view_list : Icons.grid_view,
            ),
            onPressed: () {
              setState(() {
                _tampilanGrid = !_tampilanGrid;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _kataKunci,
              decoration: InputDecoration(
                hintText: 'Cari menu',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _kataKunci.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Hapus pencarian',
                        onPressed: () {
                          _kataKunci.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onChanged: (teks) {
                setState(() {});
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 8,
              children: [
                _chipKategori('semua'),
                _chipKategori('makanan'),
                _chipKategori('minuman'),
              ],
            ),
          ),
          Expanded(
            child: _isiMenu(hasil),
          ),
          SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.teal.shade50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Menu tersedia: $jumlahMenuTersedia'),
                  Text('Total harga: Rp$totalHarga'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _isiMenu(List<Menu> hasil) {
    if (_keadaan == KeadaanMuat.memuat) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_keadaan == KeadaanMuat.gagal) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                _pesanGalat ?? 'Terjadi kesalahan',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _muat,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (hasil.isEmpty) {
      return const Center(
        child: Text('Menu tidak ditemukan'),
      );
    }

    if (_tampilanGrid) {
      return LayoutBuilder(
        builder: (context, batasan) {
          final jumlahKolom = batasan.maxWidth < 600 ? 1 : 2;
          final rasio = jumlahKolom == 1 ? 2.5 : 1.0;

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: jumlahKolom,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: rasio,
            ),
            itemCount: hasil.length,
            itemBuilder: (context, indeks) {
              final menu = hasil[indeks];

              return InkWell(
                onTap: () => _bukaRinciMenu(menu),
                child: KartuMenuPetak(menu: menu),
              );
            },
          );
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: hasil.length,
      itemBuilder: (context, indeks) {
        final menu = hasil[indeks];

        return InkWell(
          onTap: () => _bukaRinciMenu(menu),
          child: KartuMenu(
            menu: menu,
            onTap: () => _bukaRinciMenu(menu),
          ),
        );
      },
    );
  }

  Widget _chipKategori(String kategori) {
    return ChoiceChip(
      label: Text(
        kategori[0].toUpperCase() + kategori.substring(1),
      ),
      selected: _kategoriTerpilih == kategori,
      onSelected: (dipilih) {
        setState(() {
          _kategoriTerpilih = kategori;
        });
      },
    );
  }
}
