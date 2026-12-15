sealed class GagalApi implements Exception {
  GagalApi(this.pesan);
  final String pesan;
}

class GagalJaringan extends GagalApi {
  GagalJaringan(super.pesan);

  @override
  String toString() => pesan;
}

class GagalValidasi extends GagalApi {
  GagalValidasi(this.errors) : super('Periksa kembali isian Anda');
  final Map<String, List<String>> errors;
  Map<String, List<String>> get kolom => errors;
}

class GagalKonflik extends GagalApi {
  GagalKonflik(super.pesan);
}

class GagalServer extends GagalApi {
  GagalServer(this.kode, super.pesan);
  final int kode;

  @override
  String toString() => 'Server $kode: $pesan';
}
