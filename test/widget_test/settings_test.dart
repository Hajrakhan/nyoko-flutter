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
import 'package:nyoko/screens/settings/settings.dart';
import 'package:provider/provider.dart';

void main() {
  setUp(() async {
    await dotenv.load(fileName: ".env");
  });
  group('Settings Screen Tests', () {
//switch account cases
    testWidgets(
        'Displays "Become a Photographer" button when logged in, able to request, and is a photographer',
        (WidgetTester tester) async {
      // Build our widget and trigger a frame.

      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProfileP()),
            ChangeNotifierProvider(create: (_) => Authentication()),
            ChangeNotifierProvider(create: (_) => BookingP()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: SettingsScreen(
              isLogedIn: true,
              isAbleToRequest: true,
              isPhotographer: true,
            ),
          )));

      //Assert - Check that button widget is present
      expect(find.text('Switch Account'), findsNothing);
    });

    testWidgets(
        'Does not display "Become a Photographer" button when logged out, able to request, and is a photographer',
        (WidgetTester tester) async {
      // Build our widget and trigger a frame.

      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProfileP()),
            ChangeNotifierProvider(create: (_) => Authentication()),
            ChangeNotifierProvider(create: (_) => BookingP()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: SettingsScreen(
              isLogedIn: false,
              isAbleToRequest: true,
              isPhotographer: true,
            ),
          )));

      //Assert - Check that button widget is present
      expect(find.text('Switch Account'), findsNothing);
    });

    testWidgets(
        'Does not display "Become a Photographer" button when logged in, not able to request, and is a photographer',
        (WidgetTester tester) async {
      // Build our widget and trigger a frame.

      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProfileP()),
            ChangeNotifierProvider(create: (_) => Authentication()),
            ChangeNotifierProvider(create: (_) => BookingP()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: SettingsScreen(
              isLogedIn: true,
              isAbleToRequest: false,
              isPhotographer: true,
            ),
          )));

      //Assert - Check that button widget is present
      expect(find.text('Switch Account'), findsOneWidget);
    });

    testWidgets(
        'if logged in: false, isAbleToRequest:false Switch account is not displayed',
        (WidgetTester tester) async {
      // Build our widget and trigger a frame.

      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProfileP()),
            ChangeNotifierProvider(create: (_) => Authentication()),
            ChangeNotifierProvider(create: (_) => BookingP()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: SettingsScreen(
              isLogedIn: false,
              isAbleToRequest: false,
              isPhotographer: true,
            ),
          )));

      //Assert - Check that button widget is present
      expect(find.text('Switch Account'), findsNothing);
    });

    testWidgets(
        'Does not display "Become a Photographer" button when logged out, not able to request, and is a photographer',
        (WidgetTester tester) async {
      // Build our widget and trigger a frame.

      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProfileP()),
            ChangeNotifierProvider(create: (_) => Authentication()),
            ChangeNotifierProvider(create: (_) => BookingP()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: SettingsScreen(
              isLogedIn: true,
              isAbleToRequest: false,
              isPhotographer: true,
            ),
          )));

      //Assert - Check that button widget is present
      expect(find.text('Switch Account'), findsOneWidget);
      expect(find.text('Login'), findsNothing);
    });
  });

  testWidgets('if logged in: false  dont display profile, display login',
      (WidgetTester tester) async {
    // Build our widget and trigger a frame.

    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileP()),
          ChangeNotifierProvider(create: (_) => Authentication()),
          ChangeNotifierProvider(create: (_) => BookingP()),
        ],
        child: MaterialApp(
          builder: EasyLoading.init(),
          home: SettingsScreen(
            isLogedIn: false,
            isAbleToRequest: false,
            isPhotographer: true,
          ),
        )));

    //Assert - Check that button widget is present
    expect(find.text('Switch Account'), findsNothing);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('if logged in: true, account is displayed and not signup',
      (WidgetTester tester) async {
    // Build our widget and trigger a frame.

    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileP()),
          ChangeNotifierProvider(create: (_) => Authentication()),
          ChangeNotifierProvider(create: (_) => BookingP()),
        ],
        child: MaterialApp(
          builder: EasyLoading.init(),
          home: SettingsScreen(
            isLogedIn: true,
            isAbleToRequest: false,
            isPhotographer: true,
          ),
        )));

    //Assert - Check that button widget is present
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Sign Up'), findsNothing);
  });

  testWidgets(
      'if logged in: true, account is not displayed, sign up is displayed',
      (WidgetTester tester) async {
    // Build our widget and trigger a frame.

    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileP()),
          ChangeNotifierProvider(create: (_) => Authentication()),
          ChangeNotifierProvider(create: (_) => BookingP()),
        ],
        child: MaterialApp(
          builder: EasyLoading.init(),
          home: SettingsScreen(
            isLogedIn: false,
            isAbleToRequest: false,
            isPhotographer: true,
          ),
        )));

    //Assert - Check that button widget is present
    expect(find.text('Account'), findsNothing);
    expect(find.text('Sign Up'), findsOneWidget);
  });

  testWidgets(
      'if logged in is true, account is  displayed, sign up is not displayed ',
      (WidgetTester tester) async {
    // Build our widget and trigger a frame.

    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileP()),
          ChangeNotifierProvider(create: (_) => Authentication()),
          ChangeNotifierProvider(create: (_) => BookingP()),
        ],
        child: MaterialApp(
          builder: EasyLoading.init(),
          home: SettingsScreen(
            isLogedIn: false,
            isAbleToRequest: false,
            isPhotographer: true,
          ),
        )));

    //Assert - Check that button widget is present
    expect(find.text('Saved Photographers'), findsNothing);
  });

  testWidgets(
      'if logged in is true,is photographer false, Saved Photographer is displayed ',
      (WidgetTester tester) async {
    // Build our widget and trigger a frame.

    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileP()),
          ChangeNotifierProvider(create: (_) => Authentication()),
          ChangeNotifierProvider(create: (_) => BookingP()),
        ],
        child: MaterialApp(
          builder: EasyLoading.init(),
          home: SettingsScreen(
            isLogedIn: false,
            isAbleToRequest: false,
            isPhotographer: true,
          ),
        )));

    //Assert - Check that button widget is present
    expect(find.text('Saved Photographers'), findsNothing);
  });

  testWidgets(
      'if logged in is false,is photographer true, Saved Photographer is not displayed ',
      (WidgetTester tester) async {
    // Build our widget and trigger a frame.

    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileP()),
          ChangeNotifierProvider(create: (_) => Authentication()),
          ChangeNotifierProvider(create: (_) => BookingP()),
        ],
        child: MaterialApp(
          builder: EasyLoading.init(),
          home: SettingsScreen(
            isLogedIn: false,
            isAbleToRequest: false,
            isPhotographer: true,
          ),
        )));

    //Assert - Check that button widget is present
    expect(find.text('Saved Photographers'), findsNothing);
  });

  testWidgets(
      'if logged in is true,is photographer true, Saved Photographer is not displayed ',
      (WidgetTester tester) async {
    // Build our widget and trigger a frame.
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileP()),
          ChangeNotifierProvider(create: (_) => Authentication()),
          ChangeNotifierProvider(create: (_) => BookingP()),
        ],
        child: MaterialApp(
          builder: EasyLoading.init(),
          home: SettingsScreen(
            isLogedIn: false,
            isAbleToRequest: false,
            isPhotographer: true,
          ),
        )));

    //Assert - Check that button widget is present
    expect(find.text('Saved Photographers'), findsNothing);
  });

  testWidgets(
      'if logged in is fale,is photographer false, Saved Photographer is not displayed ',
      (WidgetTester tester) async {
    // Build our widget and trigger a frame.
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileP()),
          ChangeNotifierProvider(create: (_) => Authentication()),
          ChangeNotifierProvider(create: (_) => BookingP()),
        ],
        child: MaterialApp(
          builder: EasyLoading.init(),
          home: SettingsScreen(
            isLogedIn: false,
            isAbleToRequest: false,
            isPhotographer: true,
          ),
        )));

    //Assert - Check that button widget is present
    expect(find.text('Saved Photographers'), findsNothing);
  });

  testWidgets('Feedback is displayed', (WidgetTester tester) async {
    // Build our widget and trigger a frame.
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileP()),
          ChangeNotifierProvider(create: (_) => Authentication()),
          ChangeNotifierProvider(create: (_) => BookingP()),
        ],
        child: MaterialApp(
          builder: EasyLoading.init(),
          home: SettingsScreen(
            isLogedIn: true,
            isAbleToRequest: true,
            isPhotographer: true,
          ),
        )));

    //Assert - Check that button widget is present
    expect(find.text('Feedback'), findsOneWidget);
  });

  testWidgets('Contact is displayed', (WidgetTester tester) async {
    // Build our widget and trigger a frame.
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileP()),
          ChangeNotifierProvider(create: (_) => Authentication()),
          ChangeNotifierProvider(create: (_) => BookingP()),
        ],
        child: MaterialApp(
          builder: EasyLoading.init(),
          home: SettingsScreen(
            isLogedIn: true,
            isAbleToRequest: true,
            isPhotographer: true,
          ),
        )));

    //Assert - Check that button widget is present
    expect(find.text('Contact'), findsOneWidget);
  });

  testWidgets('Invite Others is displayed', (WidgetTester tester) async {
    // Build our widget and trigger a frame.

    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileP()),
          ChangeNotifierProvider(create: (_) => Authentication()),
          ChangeNotifierProvider(create: (_) => BookingP()),
        ],
        child: MaterialApp(
          builder: EasyLoading.init(),
          home: SettingsScreen(
            isLogedIn: true,
            isAbleToRequest: true,
            isPhotographer: true,
          ),
        )));

    //Assert - Check that button widget is present
    expect(find.text('Invite Others'), findsOneWidget);
  });

  testWidgets('Logout is displayed', (WidgetTester tester) async {
    // Build our widget and trigger a frame.

    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileP()),
          ChangeNotifierProvider(create: (_) => Authentication()),
          ChangeNotifierProvider(create: (_) => BookingP()),
        ],
        child: MaterialApp(
          builder: EasyLoading.init(),
          home: SettingsScreen(
            isLogedIn: true,
            isAbleToRequest: true,
            isPhotographer: true,
          ),
        )));

    //Assert - Check that button widget is present
    expect(find.text('Logout'), findsOneWidget);
  });

// become a photgrapher
}
