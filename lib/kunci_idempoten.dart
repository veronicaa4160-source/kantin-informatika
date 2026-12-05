import 'dart:math';

String buatKunciIdempoten() {
  final acak = Random.secure();

  final bagian = List<int>.generate(16, (_) => acak.nextInt(256));

  final heks = bagian.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  return '${DateTime.now().millisecondsSinceEpoch}-$heks';
}
