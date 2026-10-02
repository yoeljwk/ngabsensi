import 'package:flutter_test/flutter_test.dart';
import 'package:absensi_app/main.dart';

void main() {
  testWidgets('Attendance App UI smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AbsensiApp());

    // Verify simple attendance elements
    expect(find.text('Attendify'), findsOneWidget);
    expect(find.text('ABSEN MASUK'), findsOneWidget);
    expect(find.text('ABSEN PULANG'), findsOneWidget);
  });
}
