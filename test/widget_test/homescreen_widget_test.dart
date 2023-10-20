import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/signup.dart';
import 'package:nyoko/screens/bookings/search.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() async => await dotenv.load(fileName: ".env"));
  group('Homescreen Widget test', () {
    testWidgets('Search Field is present on homescreen',
        (WidgetTester tester) async {
      // Build our widget and trigger a frame.

      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProfileP()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: const HomeScreen(),
          )));

      //Assert - Check that button widget is present
      expect(find.byType(TextFormField), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('Hint in Search field is Search', (WidgetTester tester) async {
      // Build our widget and trigger a frame.

      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProfileP()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: const HomeScreen(),
          )));

      expect(find.text('Search'), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });
}
