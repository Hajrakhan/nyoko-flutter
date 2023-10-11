import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/explorep.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/signup.dart';
import 'package:nyoko/screens/bookings/search.dart';
import 'package:nyoko/screens/explore.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:nyoko/screens/photoshoots.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: ".env");
  });
  group('Explore Class', () {
    testWidgets('Text "Search Photographer by username" is shown on top',
        (WidgetTester tester) async {
      // Build our widget and trigger a frame.

      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProfileP()),
            ChangeNotifierProvider(create: (_) => Authentication()),
            ChangeNotifierProvider(create: (_) => ExploreProvider()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: const ExploreScreen(),
          )));

      final tab1 = find.text('Search Photographer by username');
      expect(tab1, findsOneWidget);
    });

    testWidgets('Check Search Photographer in hint field is shown ',
        (WidgetTester tester) async {
      // Build our widget and trigger a frame.

      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProfileP()),
            ChangeNotifierProvider(create: (_) => Authentication()),
            ChangeNotifierProvider(create: (_) => ExploreProvider()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: const ExploreScreen(),
          )));

      final tab1 = find.text('Search Photographer');
      expect(tab1, findsOneWidget);
    });

    testWidgets('Check Recommended is shown ', (WidgetTester tester) async {
      // Build our widget and trigger a frame.

      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProfileP()),
            ChangeNotifierProvider(create: (_) => Authentication()),
            ChangeNotifierProvider(create: (_) => ExploreProvider()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: const ExploreScreen(),
          )));

      final tab1 = find.text('Recommended');
      expect(tab1, findsOneWidget);
    });
  });
}
