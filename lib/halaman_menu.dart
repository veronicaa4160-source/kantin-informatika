import 'package:flutter/material.dart';

import 'menu.dart';
import 'kartu_menu.dart';
import 'halaman_rinci_menu.dart';
import 'provider_menu.dart';

class HalamanMenu extends StatefulWidget {
  const HalamanMenu({super.key, this.provider});

  final ProviderMenu? provider;

  @override
  State<HalamanMenu> createState() => _HalamanMenuState();
}

class _HalamanMenuState extends State<HalamanMenu> {
  late final ProviderMenu _provider;
  late final bool _memilikiProvider;

  String _kategoriTerpilih = 'semua';
  bool _tampilanGrid = false;

  late final TextEditingController _kataKunci;

  @override
  void initState() {
    super.initState();

    _kataKunci = TextEditingController();

    _memilikiProvider = widget.provider == null;
    _provider = widget.provider ?? ProviderMenu();
    _provider.addListener(_perbarui);

    _muat();
  }

  void _perbarui() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _kataKunci.dispose();
    _provider.removeListener(_perbarui);

    if (_memilikiProvider) {
      _provider.dispose();
    }

    super.dispose();
  }

  Future<void> _muat() async {
    await _provider.muat();
  }

  String _format(DateTime? waktu) {
    if (waktu == null) return '-';

    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');

    return 'pukul $jam.$menit';
  }

  List<Menu> get menuTersaring {
    final kunci = _kataKunci.text.toLowerCase().trim();

    var hasil = _provider.daftar.where((menu) {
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
      MaterialPageRoute(builder: (context) => HalamanRinciMenu(menu: menu)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuTersedia = _provider.daftar
        .where((menu) => menu.tersedia)
        .toList();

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
          // Tombol membuka halaman Cek Lokasi
          IconButton(
            tooltip: 'Cek Lokasi',
            icon: const Icon(Icons.location_on),
            onPressed: () {
              Navigator.pushNamed(context, '/lokasi');
            },
          ),

          // Tombol membuka halaman Foto Menu
          IconButton(
            tooltip: 'Foto Menu',
            icon: const Icon(Icons.camera_alt),
            onPressed: () {
              Navigator.pushNamed(context, '/foto-menu');
            },
          ),

          // Tombol mengubah tampilan daftar dan petak
          IconButton(
            tooltip: _tampilanGrid ? 'Tampilkan daftar' : 'Tampilkan petak',
            icon: Icon(_tampilanGrid ? Icons.view_list : Icons.grid_view),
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

          // Pemberitahuan jika data berasal dari cache
          if (_provider.dariCache)
            Container(
              width: double.infinity,
              color: Colors.amber.shade100,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                'Menampilkan data tersimpan per ${_format(_provider.diperbaruiPada)}',
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
            ),

          Expanded(child: _isiMenu(hasil)),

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
    if (_provider.keadaan == KeadaanMuat.memuat) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_provider.keadaan == KeadaanMuat.gagal) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              Text(
                _provider.pesanGalat ?? 'Terjadi kesalahan',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _muat, child: const Text('Coba Lagi')),
            ],
          ),
        ),
      );
    }

    if (hasil.isEmpty) {
      return const Center(child: Text('Menu tidak ditemukan'));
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
          child: KartuMenu(menu: menu, onTap: () => _bukaRinciMenu(menu)),
        );
      },
    );
  }

  Widget _chipKategori(String kategori) {
    return ChoiceChip(
      label: Text(kategori[0].toUpperCase() + kategori.substring(1)),
      selected: _kategoriTerpilih == kategori,
      onSelected: (dipilih) {
        setState(() {
          _kategoriTerpilih = kategori;
        });
      },
    );
  }
}
