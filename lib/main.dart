
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:kantin_informatika/halaman/halaman_foto_menu.dart';
import 'package:kantin_informatika/halaman/halaman_lokasi.dart';

import 'firebase_options.dart';
import 'halaman_utama.dart';
import 'halaman_tentang.dart';
import 'layanan_notifikasi.dart';
import 'halaman_pesanan.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const AplikasiKantin());
}

class AplikasiKantin extends StatelessWidget {
  const AplikasiKantin({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: kunciNavigasi,
      scaffoldMessengerKey: kunciSnackbar,
      debugShowCheckedModeBanner: false,
      title: 'Kantin Informatika',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
        ),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HalamanUtama(),
        '/tentang': (context) => const HalamanTentang(),
        '/foto-menu': (context) => const HalamanFotoMenu(),
        '/lokasi': (context) => const HalamanLokasi(),
        '/pesanan': (context) => const HalamanPesanan(),
        
      },
    );
  }
}
