import 'package:flutter_test/flutter_test.dart';
import 'package:manage_vidio/main.dart';

void main() {
  testWidgets('App smoke test - Login screen loads', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const HistopelManageApp());

    // Verify that the login screen shows "Selamat Datang".
    expect(find.text('Selamat Datang'), findsOneWidget);
    
    // Verify that the login button is present.
    expect(find.text('Login Sekarang'), findsOneWidget);
  });
}
