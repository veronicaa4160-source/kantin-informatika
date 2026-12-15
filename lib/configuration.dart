import 'package:flutter/services.dart';

final alamatDasar = switch (appFlavor) {
  'dev' => 'http://10.0.2.2:8000',
  _ => 'https://lkm-kantin-backend.shinboyman28.workers.dev',
};
