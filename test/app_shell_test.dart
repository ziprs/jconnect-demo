import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('aplikasi memuat dan label MODE DEMO tampil', (tester) async {
    await pumpApp(tester);
    expect(find.text('MODE DEMO'), findsOneWidget);
    await settle(tester, const Duration(seconds: 4));
    expect(find.text('MODE DEMO'), findsOneWidget);
  });
}
