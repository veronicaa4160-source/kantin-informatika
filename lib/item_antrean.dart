import 'dart:convert';

import 'draft_pesanan.dart';

class ItemAntrean {
  ItemAntrean({
    required this.id,
    required this.kunciIdempoten,
    required this.draft,
    required this.percobaan,
    required this.dibuatPada,
    this.status = 'menunggu',
    this.pesanGalat,
    this.responsServer,
  });

  final int id;
  final String kunciIdempoten;
  final DraftPesanan draft;
  final int percobaan;
  final DateTime dibuatPada;
  final String status;
  final String? pesanGalat;
  final Map<String, dynamic>? responsServer;

  String get ringkasan => '${draft.namaPembeli} · ${draft.item.length} item';

  String? get nomorPesananResmi => _nilaiServer(['nomor_pesanan']);

  String? get idPesananServer => _nilaiServer(['id']);

  String? _nilaiServer(List<String> kunci) {
    for (final namaKunci in kunci) {
      final nilai = responsServer?[namaKunci];
      if (nilai is String && nilai.isNotEmpty) return nilai;
      if (nilai is num) return nilai.toString();
    }
    return null;
  }

  static ItemAntrean dariBaris(Map<String, Object?> b) {
    final muatan = jsonDecode(b['muatan'] as String) as Map<String, dynamic>;
    final responsMentah = b['respons_server'] as String?;
    final responsServer = responsMentah == null
        ? null
        : Map<String, dynamic>.from(
            jsonDecode(responsMentah) as Map<dynamic, dynamic>,
          );

    return ItemAntrean(
      id: b['id'] as int,
      kunciIdempoten: b['kunci_idempoten'] as String,
      draft: DraftPesanan.fromJson(muatan),
      percobaan: b['percobaan'] as int,
      dibuatPada: DateTime.fromMillisecondsSinceEpoch(b['dibuat_pada'] as int),
      status: b['status'] as String,
      pesanGalat: b['pesan_galat'] as String?,
      responsServer: responsServer,
    );
  }
}
