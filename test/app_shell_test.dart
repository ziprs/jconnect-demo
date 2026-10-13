import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/app.dart';

void main() {
  testWidgets('aplikasi memuat dan label MODE DEMO tampil', (tester) async {
    await tester.pumpWidget(const JConnectDemoApp());
    await tester.pump();
    expect(find.text('MODE DEMO'), findsOneWidget);
  });
}
