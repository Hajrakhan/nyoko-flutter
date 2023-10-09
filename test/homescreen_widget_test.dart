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
  testWidgets('Search Field is present on homescreen',
      (WidgetTester tester) async {
    // Build our widget and trigger a frame.
    await dotenv.load(fileName: ".env");
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileP()),
        ],
        child: MaterialApp(
          builder: EasyLoading.init(),
          home: const HomeScreen(),
        )));

    var fab = find.byType(TextFormField);

    //Assert - Check that button widget is present
    expect(fab, findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('Hint in Search field is Search', (WidgetTester tester) async {
    // Build our widget and trigger a frame.
    await dotenv.load(fileName: ".env");
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileP()),
        ],
        child: MaterialApp(
          builder: EasyLoading.init(),
          home: const HomeScreen(),
        )));

    final fab = find.text('Search');

    //Assert - Check that button widget is present
    expect(fab, findsOneWidget);
    final fab1 = find.text('Find a professional photographer in Qatar');

    //Assert - Check that button widget is present
    expect(fab, findsOneWidget);
    await tester.pumpAndSettle();
  });
}
