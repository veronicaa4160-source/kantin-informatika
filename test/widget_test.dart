import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';

import 'package:kantin_informatika/main.dart';
import 'package:firebase_core_platform_interface/test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });

  testWidgets('Aplikasi menampilkan tab keranjang pesanan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AplikasiKantin());
    await tester.pump();

    expect(find.text('Keranjang'), findsOneWidget);
  });
}
