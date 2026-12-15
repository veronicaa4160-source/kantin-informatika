import 'package:flutter/material.dart';

import '../menu.dart';
import 'sumber_lokal.dart';
import 'layanan_api.dart';
import '../repo_menu_api.dart';

class ProviderMenu extends ChangeNotifier {
  KeadaanMuat _keadaan = KeadaanMuat.awal;
  List<Menu> _daftar = const [];
  String? _pesanGalat;
  bool _dariCache = false;
  DateTime? _diperbaruiPada;
  bool _sedangMuat = false;
  bool _muatDimintaLagi = false;

  KeadaanMuat get keadaan => _keadaan;
  List<Menu> get daftar => _daftar;
  String? get pesanGalat => _pesanGalat;
  bool get dariCache => _dariCache;
  DateTime? get diperbaruiPada => _diperbaruiPada;

  final RepositoriMenuApi _repositori;

  ProviderMenu({LayananApi? layanan, SumberLokalMenu? lokal})
    : _repositori = RepositoriMenuApi(
        layanan: layanan ?? LayananApi(),
        lokal: lokal ?? SumberLokalMenu(),
      );

  Future<void> muat() async {
    if (_sedangMuat) {
      _muatDimintaLagi = true;
      return;
    }

    _sedangMuat = true;
    try {
      do {
        _muatDimintaLagi = false;
        await _muatSekali();
      } while (_muatDimintaLagi);
    } finally {
      _sedangMuat = false;
    }
  }

  Future<void> _muatSekali() async {
    _keadaan = KeadaanMuat.memuat;
    _pesanGalat = null;

    notifyListeners();

    try {
      final hasil = await _repositori.ambilMenu();

      debugPrint('========== HASIL MUAT MENU ==========');
      debugPrint('DARI CACHE: ${hasil.dariCache}');
      debugPrint('WAKTU UPDATE: ${hasil.diperbaruiPada}');
      debugPrint('JUMLAH MENU: ${hasil.daftar.length}');
      debugPrint('=====================================');

      _daftar = hasil.daftar;
      _dariCache = hasil.dariCache;
      _diperbaruiPada = hasil.diperbaruiPada;

      _keadaan = KeadaanMuat.berhasil;
    } catch (e) {
      debugPrint('GALAT: $e');

      _pesanGalat = e.toString();
      _keadaan = KeadaanMuat.gagal;
    }

    notifyListeners();
  }
}

enum KeadaanMuat { awal, memuat, berhasil, gagal }
