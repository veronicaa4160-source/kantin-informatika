// lib/model/draft_pesanan.dart
class DraftPesanan {
  DraftPesanan({required this.namaPembeli, required this.item, this.catatan});

  final String namaPembeli;
  final String? catatan;
  final List<ItemDraft> item;

  Map<String, dynamic> toJson() => {
    'nama_pembeli': namaPembeli,
    'catatan': catatan,
    'item': item.map((e) => e.toJson()).toList(),
  };
}

class ItemDraft {
  ItemDraft({required this.menuId, required this.porsi});
  final int menuId;
  final int porsi;

  Map<String, dynamic> toJson() => {'menu_id': menuId, 'porsi': porsi};
}
