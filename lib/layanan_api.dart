import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'configuration.dart';
import 'menu.dart';
import 'draft_pesanan.dart';

class LayananApi {
  // Mengambil daftar menu (GET)
  Future<List<Menu>> ambilMenu() async {
    final alamat = Uri.parse('$alamatDasar/api/menu');

    debugPrint('MENGHUBUNGI: $alamat');

    final tanggapan = await _kirim(
      () => http.get(alamat, headers: {'Accept': 'application/json'}),
    );

    debugPrint('STATUS : ${tanggapan.statusCode}');
    debugPrint('TUBUH  : ${tanggapan.body}');

    if (tanggapan.statusCode != 200) {
      _lemparGalat(tanggapan);
    }

    final tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;

    final data = tubuh['data'] as List<dynamic>;

    return data.map((e) => Menu.fromJson(e as Map<String, dynamic>)).toList();
  }

  // Mengirim pesanan (POST)
  Future<Pesanan> kirimPesanan(
    DraftPesanan draft, {
    required String kunciIdempoten,
  }) async {
    debugPrint('MENGIRIM PESANAN...');
    debugPrint('DATA PESANAN: ${jsonEncode(draft.toJson())}');

    final tanggapan = await _kirim(
      () => http.post(
        Uri.parse('$alamatDasar/api/pesanan'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'X-Kunci-Idempoten': kunciIdempoten,
        },
        body: jsonEncode(draft.toJson()),
      ),
    );

    debugPrint('POST STATUS : ${tanggapan.statusCode}');
    debugPrint('POST TUBUH  : ${tanggapan.body}');

    if (tanggapan.statusCode == 200 || tanggapan.statusCode == 201) {
      final tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;

      return Pesanan.fromJson(tubuh['data'] as Map<String, dynamic>);
    }

    _lemparGalat(tanggapan);
  }
}

// Model hasil pesanan
class Pesanan {
  Pesanan.fromJson(Map<String, dynamic> json) : data = json;

  final Map<String, dynamic> data;
}

// Menangani galat dari respons server
Never _lemparGalat(http.Response tanggapan) {
  Map<String, dynamic> tubuh;

  try {
    tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;
  } catch (_) {
    throw GagalServer(tanggapan.statusCode, 'Tanggapan server tidak terbaca');
  }

  final pesan = tubuh['message'] as String? ?? 'Galat di server';

  switch (tanggapan.statusCode) {
    case 422:
      final mentah =
          (tubuh['errors'] as Map<String, dynamic>?) ??
          const <String, dynamic>{};

      throw GagalValidasi(
        mentah.map(
          (kolom, daftar) => MapEntry(
            kolom,
            (daftar as List).map((e) => e.toString()).toList(),
          ),
        ),
      );

    case 409:
      throw GagalKonflik(pesan);

    default:
      throw GagalServer(tanggapan.statusCode, pesan);
  }
}

// Mengirim permintaan dengan batas waktu 10 detik
Future<http.Response> _kirim(Future<http.Response> Function() aksi) async {
  try {
    return await aksi().timeout(const Duration(seconds: 10));
  } on SocketException {
    throw GagalJaringan('Tidak ada sambungan ke server');
  } on TimeoutException {
    throw GagalJaringan('Server tidak menjawab dalam 10 detik');
  } on http.ClientException {
    throw GagalJaringan('Sambungan terputus');
  }
}

// Class untuk jenis-jenis galat
class GagalJaringan implements Exception {
  final String pesan;

  GagalJaringan(this.pesan);

  @override
  String toString() => pesan;
}

class GagalServer implements Exception {
  final int statusCode;
  final String pesan;

  GagalServer(this.statusCode, this.pesan);

  @override
  String toString() => 'Server $statusCode: $pesan';
}

class GagalValidasi implements Exception {
  final Map<String, List<String>> errors;

  GagalValidasi(this.errors);

  @override
  String toString() => 'Validasi gagal: $errors';
}

class GagalKonflik implements Exception {
  final String pesan;

  GagalKonflik(this.pesan);

  @override
  String toString() => pesan;
}
