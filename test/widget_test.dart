import 'package:flutter_test/flutter_test.dart';

import 'package:kantin_informatika/main.dart';

void main() {
  testWidgets('Aplikasi menampilkan tab keranjang pesanan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AplikasiKantin());
    await tester.pump();

    expect(find.text('Keranjang'), findsOneWidget);
  });
}
