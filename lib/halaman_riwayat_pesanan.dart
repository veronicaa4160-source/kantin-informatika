import 'package:flutter/material.dart';

import 'item_antrean.dart';
import 'kunci_idempoten.dart';
import 'layanan_api.dart';
import 'pengirim_antrean.dart';
import 'sumber_lokal.dart';

class HalamanRiwayatPesanan extends StatefulWidget {
  const HalamanRiwayatPesanan({super.key, this.lokal, this.pengirim});

  final SumberLokalMenu? lokal;
  final PengirimAntrean? pengirim;

  @override
  State<HalamanRiwayatPesanan> createState() => _HalamanRiwayatPesananState();
}

class _HalamanRiwayatPesananState extends State<HalamanRiwayatPesanan> {
  late final SumberLokalMenu _lokal = widget.lokal ?? SumberLokalMenu();
  late final PengirimAntrean _pengirim =
      widget.pengirim ?? PengirimAntrean(layanan: LayananApi(), lokal: _lokal);
  List<ItemAntrean> _daftar = [];
  bool _memuat = true;
  bool _sinkronisasi = false;
  String? _galatMuat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final daftar = await _lokal.ambilSemuaAntrean();
      if (!mounted) return;
      setState(() {
        _daftar = daftar;
        _galatMuat = null;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _galatMuat = e.toString();
        _memuat = false;
      });
    }
  }

  String _formatWaktu(DateTime waktu) {
    final tanggal =
        '${waktu.year}-${waktu.month.toString().padLeft(2, '0')}-${waktu.day.toString().padLeft(2, '0')}';
    final jam =
        '${waktu.hour.toString().padLeft(2, '0')}:${waktu.minute.toString().padLeft(2, '0')}:${waktu.second.toString().padLeft(2, '0')}';
    return '$tanggal\n$jam';
  }

  Future<void> _kirimMenunggu({ItemAntrean? pesanUlang}) async {
    if (_sinkronisasi || _pengirim.sedangJalan) return;
    setState(() => _sinkronisasi = true);

    try {
      if (pesanUlang != null) {
        await _lokal.antrekan(
          kunci: buatKunciIdempoten(),
          draft: pesanUlang.draft,
        );
      }

      final ringkasan = await _pengirim.jalankan();
      await _muat();

      if (mounted) {
        final awalan = pesanUlang == null
            ? 'Sinkronisasi selesai'
            : 'Pesanan ulang dibuat dengan kunci baru';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$awalan: ${ringkasan.terkirim} terkirim, '
              '${ringkasan.gagal} gagal, ${ringkasan.ditunda} ditunda.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Sinkronisasi gagal: $e')));
    } finally {
      if (mounted) setState(() => _sinkronisasi = false);
    }
  }

  Widget _status(ItemAntrean item) {
    final (label, warnaLatar, warnaTeks) = switch (item.status) {
      'terkirim' => ('TERKIRIM', Colors.green.shade100, Colors.green.shade900),
      'gagal' => ('GAGAL', Colors.red.shade100, Colors.red.shade900),
      _ => (
        'MENUNGGU TERKIRIM',
        Colors.amber.shade100,
        Colors.deepOrange.shade900,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: warnaTeks,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _rincianStatus(ItemAntrean item) {
    if (item.status == 'terkirim') {
      final nomor = item.nomorPesananResmi;
      final idServer = item.idPesananServer;
      if (nomor != null) return Text('Nomor pesanan: $nomor');
      if (idServer != null) return Text('ID server: $idServer');
      return const Text('Server mengonfirmasi pesanan.');
    }

    if (item.status == 'gagal') {
      return Text('Alasan: ${item.pesanGalat ?? 'Pesanan ditolak server.'}');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pesanan tersimpan di perangkat dan belum dikonfirmasi server.',
        ),
        if (item.pesanGalat != null) ...[
          const SizedBox(height: 4),
          Text('Kendala terakhir: ${item.pesanGalat}'),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan Menunggu'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Kirim pesanan menunggu',
            onPressed: _sinkronisasi || _pengirim.sedangJalan
                ? null
                : _kirimMenunggu,
            icon: _sinkronisasi
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.sync),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _muat,
        child: _memuat
            ? const Center(child: CircularProgressIndicator())
            : _galatMuat != null
            ? ListView(
                children: [
                  const SizedBox(height: 160),
                  Center(child: Text('Gagal membaca riwayat: $_galatMuat')),
                ],
              )
            : _daftar.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 180),
                  Center(child: Text('Belum ada riwayat pesanan')),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _daftar.length,
                itemBuilder: (context, indeks) {
                  final item = _daftar[indeks];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.draft.namaPembeli,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${item.draft.item.length} item',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Dibuat:',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    Text(
                                      _formatWaktu(item.dibuatPada),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(child: _status(item)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _rincianStatus(item),
                          if (item.status == 'gagal') ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton.icon(
                                onPressed:
                                    _sinkronisasi || _pengirim.sedangJalan
                                    ? null
                                    : () => _kirimMenunggu(pesanUlang: item),
                                icon: const Icon(Icons.replay),
                                label: const Text('Pesan Ulang'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
