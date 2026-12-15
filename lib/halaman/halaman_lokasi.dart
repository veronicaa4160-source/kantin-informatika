import 'package:flutter/material.dart';

import '../layanan_lokasi.dart';

class HalamanLokasi extends StatefulWidget {
  const HalamanLokasi({super.key});

  @override
  State<HalamanLokasi> createState() => _HalamanLokasiState();
}

class _HalamanLokasiState extends State<HalamanLokasi> {
  String _info = 'Tekan tombol untuk mengecek lokasi';
  bool _memuat = false;

  Future<void> _cek() async {
    setState(() => _memuat = true);
    String hasil;

    try {
      final p = await ambilPosisi();
      hasil =
          'Lat ${p.latitude.toStringAsFixed(5)}\n'
          'Lng ${p.longitude.toStringAsFixed(5)}\n'
          'Akurasi ${p.accuracy.round()} m';
    } on GagalLokasi catch (e) {
      hasil = e.pesan;
    }

    if (!mounted) return;

    setState(() {
      _info = hasil;
      _memuat = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cek Lokasi')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_info, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _memuat ? null : _cek,
              child: Text(_memuat ? 'Mencari...' : 'Cek lokasi saya'),
            ),
          ],
        ),
      ),
    );
  }
}
