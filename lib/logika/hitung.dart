class ItemPesanan {
  const ItemPesanan(this.nama, this.harga, this.jumlah);
  final String nama;
  final int harga;
  final int jumlah;
}

int hitungTotal(List<ItemPesanan> isi, {int ongkir = 0}) =>
    isi.fold<int>(0, (jml, i) => jml + i.harga * i.jumlah) + ongkir;
