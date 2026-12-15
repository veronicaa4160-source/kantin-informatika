import 'package:flutter/material.dart';

import 'menu.dart';
import 'layanan_api.dart';
import 'draft_pesanan.dart';
import 'hasil_kirim.dart';
import 'sumber_lokal.dart';
import 'repositori_pesanan_api.dart';

class FormPesanan extends StatefulWidget {
  const FormPesanan({super.key, required this.menu});

  final Menu menu;

  @override
  State<FormPesanan> createState() => _FormPesananState();
}

class _FormPesananState extends State<FormPesanan> {
  final _kunciForm = GlobalKey<FormState>();

  int _jumlahPorsi = 1;
  String _nama = '';
  String? _catatan;

  String? _galatNama;
  bool _sedangKirim = false;
  bool _sudahDiisi = false;

  Future<void> _simpan() async {
    if (_sedangKirim) return;

    if (!_kunciForm.currentState!.validate()) return;

    _kunciForm.currentState!.save();

    setState(() {
      _galatNama = null;
      _sedangKirim = true;
    });

    try {
      final repositori = RepositoriPesananApi(
        layanan: LayananApi(),
        lokal: SumberLokalMenu(),
      );
      final hasil = await repositori.buatPesanan(_bangunDraft());

      if (!mounted) return;

      Navigator.of(context).pop<HasilKirim>(hasil);
    } on GagalValidasi catch (e) {
      if (!mounted) return;

      setState(() {
        _galatNama = e.errors['nama_pembeli']?.first ?? e.pesan;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _sedangKirim = false;
        });
      }
    }
  }

  DraftPesanan _bangunDraft() {
    return DraftPesanan(
      namaPembeli: _nama,
      catatan: _catatan,
      item: [ItemDraft(menuId: widget.menu.id, porsi: _jumlahPorsi)],
    );
  }

  Future<bool> _tanyaKeluar() async {
    final jawaban = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Keluar tanpa menyimpan?'),
          content: const Text('Isian pesanan Anda akan hilang.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    return jawaban ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<HasilKirim>(
      canPop: !_sudahDiisi,
      onPopInvokedWithResult: (sudahTutup, hasil) async {
        if (sudahTutup) return;

        final jadiKeluar = await _tanyaKeluar();

        if (jadiKeluar && context.mounted) {
          Navigator.of(context).pop<HasilKirim>();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Pesan ${widget.menu.nama}'),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _kunciForm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.menu.nama,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text('Harga: Rp${widget.menu.harga}'),

                const SizedBox(height: 16),

                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Nama pemesan',
                    border: const OutlineInputBorder(),
                    errorText: _galatNama,
                  ),
                  validator: (nilai) {
                    if (nilai != null &&
                        nilai.trim().isNotEmpty &&
                        nilai.trim().length < 3) {
                      return 'Nama minimal 3 huruf';
                    }

                    return null;
                  },
                  onSaved: (nilai) {
                    _nama = nilai!.trim();
                  },
                  onChanged: (nilai) {
                    if (_galatNama != null) {
                      setState(() {
                        _galatNama = null;
                      });
                    }

                    if (!_sudahDiisi && nilai.trim().isNotEmpty) {
                      setState(() {
                        _sudahDiisi = true;
                      });
                    }
                  },
                ),

                const SizedBox(height: 12),

                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Jumlah porsi (1–10)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (nilai) {
                    if (nilai == null || nilai.trim().isEmpty) {
                      return 'Jumlah porsi wajib diisi';
                    }

                    final angka = int.tryParse(nilai.trim());

                    if (angka == null) {
                      return 'Isi dengan angka saja';
                    }

                    if (angka < 1 || angka > 10) {
                      return 'Pesanan 1 sampai 10 porsi';
                    }

                    return null;
                  },
                  onSaved: (nilai) {
                    _jumlahPorsi = int.parse(nilai!.trim());
                  },
                  onChanged: (nilai) {
                    if (!_sudahDiisi && nilai.trim().isNotEmpty) {
                      setState(() {
                        _sudahDiisi = true;
                      });
                    }
                  },
                ),

                const SizedBox(height: 12),

                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (nilai) {
                    _catatan = nilai?.trim();
                  },
                  onChanged: (nilai) {
                    if (!_sudahDiisi && nilai.trim().isNotEmpty) {
                      setState(() {
                        _sudahDiisi = true;
                      });
                    }
                  },
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _sedangKirim ? null : _simpan,
                    child: Text(_sedangKirim ? 'Mengirim...' : 'Kirim pesanan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
