
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

// Menyiapkan izin notifikasi dan mengambil token FCM
Future<String?> siapkanNotifikasi() async {
  final fcm = FirebaseMessaging.instance;
  final izin = await fcm.requestPermission();

  if (izin.authorizationStatus == AuthorizationStatus.denied) {
    debugPrint('Izin notifikasi ditolak');
    return null;
  }

  final tokenFuture = fcm.onRegistered.first;
  await fcm.register();
  final token = await tokenFuture;
  debugPrint('TOKEN FCM: $token');

  return token;
}

// Kunci untuk navigasi dan SnackBar
final kunciNavigasi = GlobalKey<NavigatorState>();
final kunciSnackbar = GlobalKey<ScaffoldMessengerState>();

void dengarkanNotifikasi() {
  // 1. Aplikasi sedang dibuka
  FirebaseMessaging.onMessage.listen((pesan) {
    debugPrint('Notifikasi diterima: ${pesan.data}');

    kunciSnackbar.currentState?.showSnackBar(
      SnackBar(
        content: Text(pesan.notification?.body ?? ''),
      ),
    );
  });

  // 2. Notifikasi diketuk saat aplikasi di latar belakang
  FirebaseMessaging.onMessageOpenedApp.listen(_bukaPesanan);

  // 3. Notifikasi diketuk saat aplikasi tertutup
  FirebaseMessaging.instance.getInitialMessage().then((pesan) {
    if (pesan != null) {
      _bukaPesanan(pesan);
    }
  });
}

// Membuka halaman detail pesanan berdasarkan ID dari notifikasi
void _bukaPesanan(RemoteMessage pesan) {
  debugPrint('DATA NOTIFIKASI: ${pesan.data}');

  final id = pesan.data['id_pesanan'];

  debugPrint('ID PESANAN: $id');

  if (id == null) {
    debugPrint('ID pesanan tidak ditemukan dalam notifikasi');
    return;
  }

  kunciNavigasi.currentState?.pushNamed(
    '/pesanan',
    arguments: id,
  );
}
