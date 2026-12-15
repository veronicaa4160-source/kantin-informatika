import 'kunci_idempoten.dart';
import 'sumber_lokal.dart';
import 'draft_pesanan.dart';
import 'hasil_kirim.dart';
import 'layanan_api.dart';
import 'repositori_pesanan.dart';

class RepositoriPesananApi implements RepositoriPesanan {
  RepositoriPesananApi({
    required LayananApi layanan,
    required SumberLokalMenu lokal,
  }) : _layanan = layanan,
       _lokal = lokal;

  final LayananApi _layanan;
  final SumberLokalMenu _lokal;

  @override
  Future<HasilKirim> buatPesanan(DraftPesanan draft) async {
    final kunci = buatKunciIdempoten();

    try {
      final pesanan = await _layanan.kirimPesanan(draft, kunciIdempoten: kunci);

      return HasilKirim.terkirim(pesanan);
    } on GagalJaringan {
      await _lokal.antrekan(kunci: kunci, draft: draft);

      return HasilKirim.diantrekan();
    }
  }
}
