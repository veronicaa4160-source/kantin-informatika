
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import 'halaman_menu.dart';
import 'halaman_riwayat_pesanan.dart';
import 'layanan_api.dart';
import 'pengirim_antrean.dart';
import 'provider_menu.dart';
import 'sumber_lokal.dart';
import 'layanan_notifikasi.dart';


class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int _indeksTab = 0;
  int _versiRiwayat = 0;
  bool? _koneksiTersedia;
  bool _sedangSinkronisasi = false;
  bool _sinkronisasiDimintaLagi = false;
  bool _muatMenuDiminta = false;

  StreamSubscription<List<ConnectivityResult>>? _subscriptionKoneksi;

  final Connectivity _konektivitas = Connectivity();
  late final SumberLokalMenu _lokal = SumberLokalMenu();
  late final ProviderMenu _providerMenu = ProviderMenu(lokal: _lokal);

  late final PengirimAntrean _pengirim = PengirimAntrean(
    layanan: LayananApi(),
    lokal: _lokal,
  );

  @override
  void initState() {
    super.initState();

    // Menyiapkan Firebase Cloud Messaging
    unawaited(siapkanNotifikasi());
    dengarkanNotifikasi();

    _subscriptionKoneksi = _konektivitas.onConnectivityChanged.listen(
      _saatKoneksiBerubah,
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Gagal memantau koneksi: $error');
      },
    );

    unawaited(_muatKoneksiAwal());
    unawaited(_sinkronkan());
  }

  Future<void> _muatKoneksiAwal() async {
    try {
      final hasil = await _konektivitas.checkConnectivity();

      if (!mounted) return;

      _koneksiTersedia ??= _adaKoneksi(hasil);
    } catch (e) {
      debugPrint('Gagal membaca koneksi: $e');
      _koneksiTersedia ??= false;
    }
  }

  bool _adaKoneksi(List<ConnectivityResult> hasil) =>
      hasil.any((jenis) => jenis != ConnectivityResult.none);

  void _saatKoneksiBerubah(List<ConnectivityResult> hasil) {
    if (!mounted) return;

    final tersedia = _adaKoneksi(hasil);
    final sebelumnya = _koneksiTersedia;

    _koneksiTersedia = tersedia;

    if (sebelumnya == false && tersedia) {
      unawaited(_sinkronkan(muatMenu: true));
    }
  }

  Future<void> _sinkronkan({bool muatMenu = false}) async {
    if (_sedangSinkronisasi) {
      _sinkronisasiDimintaLagi = true;
      _muatMenuDiminta = _muatMenuDiminta || muatMenu;
      return;
    }

    _sedangSinkronisasi = true;

    try {
      final ringkasan = await _pengirim.jalankan();

      if (muatMenu) {
        await _providerMenu.muat();
      }

      if (mounted) {
        setState(() => _versiRiwayat++);

        if (ringkasan.gagal > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${ringkasan.gagal} pesanan gagal disinkronkan',
              ),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Sinkronisasi antrean gagal: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sinkronisasi gagal: $e'),
          ),
        );
      }
    } finally {
      _sedangSinkronisasi = false;

      if (mounted && _sinkronisasiDimintaLagi) {
        final muatMenuBerikutnya = _muatMenuDiminta;

        _sinkronisasiDimintaLagi = false;
        _muatMenuDiminta = false;

        unawaited(
          _sinkronkan(muatMenu: muatMenuBerikutnya),
        );
      }
    }
  }

  @override
  void dispose() {
    unawaited(_subscriptionKoneksi?.cancel());
    _providerMenu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isiTab = <Widget>[
      HalamanMenu(provider: _providerMenu),
      HalamanRiwayatPesanan(
        key: ValueKey(_versiRiwayat),
        lokal: _lokal,
        pengirim: _pengirim,
      ),
      const Center(child: Text('Halaman akun')),
    ];

    return Scaffold(
      body: isiTab[_indeksTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeksTab,
        onDestinationSelected: (indeks) {
          setState(() {
            _indeksTab = indeks;

            if (indeks == 1) {
              _versiRiwayat++;
            }
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart),
            label: 'Keranjang',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'Akun',
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Text('Kantin Informatika'),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Tentang'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/tentang');
              },
            ),
          ],
        ),
      ),
    );
  }
}
