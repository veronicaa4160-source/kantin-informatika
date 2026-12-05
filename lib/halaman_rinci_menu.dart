import 'package:flutter/material.dart';

import 'menu.dart';
import 'form_pesanan.dart';
import 'layanan_api.dart';

class HalamanRinciMenu extends StatefulWidget {
  const HalamanRinciMenu({super.key, required this.menu});

  final Menu menu;

  @override
  State<HalamanRinciMenu> createState() => _HalamanRinciMenuState();
}

class _HalamanRinciMenuState extends State<HalamanRinciMenu> {
  bool _sudahDipesan = false;

  Future<void> _bukaForm() async {
    final hasil = await Navigator.of(context).push<Pesanan>(
      MaterialPageRoute<Pesanan>(
        builder: (context) => FormPesanan(menu: widget.menu),
      ),
    );

    if (!mounted || hasil == null) return;

    setState(() {
      _sudahDipesan = true;
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Pesanan berhasil dibuat')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.menu.nama)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kategori: ${widget.menu.kategori}'),
            Text('Harga: Rp${widget.menu.harga}'),
            Text(widget.menu.catatan ?? 'Tanpa catatan'),
            Text(widget.menu.tersedia ? 'Tersedia' : 'Sedang habis'),
            const SizedBox(height: 24),
            Text(_sudahDipesan ? 'Pesanan berhasil dibuat' : 'Belum dipesan'),
            const SizedBox(height: 16),
            FilledButton(onPressed: _bukaForm, child: const Text('Pesan')),
          ],
        ),
      ),
    );
  }
}
