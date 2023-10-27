import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/signup.dart';
import 'package:nyoko/screens/bookings/search.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:nyoko/screens/photoshoots.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() async => await dotenv.load(fileName: ".env"));
  group('Photoshoot screen widget test', () {
    // testWidgets('Tab bar is loaded', (WidgetTester tester) async {
    //   // Build our widget and trigger a frame.

    //   await tester.pumpWidget(MultiProvider(
    //       providers: [
    //         ChangeNotifierProvider(create: (_) => ProfileP()),
    //         ChangeNotifierProvider(create: (_) => Authentication()),
    //         ChangeNotifierProvider(create: (_) => BookingP()),
    //       ],
    //       child: MaterialApp(
    //         builder: EasyLoading.init(),
    //         home: const PhotoshootScreen(),
    //       )));

    //   var fab = find.byType(ContainedTabBarView);

    //   //Assert - Check that button widget is present
    //   expect(fab, findsOneWidget);
    // });

    //   testWidgets('tab names are active,past and Cancelled displayed correctly',
    //       (WidgetTester tester) async {
    //     // Build our widget and trigger a frame.

    //     await tester.pumpWidget(MultiProvider(
    //         providers: [
    //           ChangeNotifierProvider(create: (_) => ProfileP()),
    //           ChangeNotifierProvider(create: (_) => Authentication()),
    //           ChangeNotifierProvider(create: (_) => BookingP()),
    //         ],
    //         child: MaterialApp(
    //           builder: EasyLoading.init(),
    //           home: const PhotoshootScreen(),
    //         )));

    //     final tab1 = find.text('Active');
    //     expect(tab1, findsOneWidget);

    //     final tab2 = find.text('Past');
    //     expect(tab2, findsOneWidget);

    //     final tab3 = find.text('Cancelled');
    //     expect(tab3, findsOneWidget);
    //   });
  });
}
