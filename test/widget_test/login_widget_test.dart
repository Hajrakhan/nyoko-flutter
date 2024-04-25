import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Login with Empty email or password',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: LoginScreen(),
    ));

    // Enter valid email and password
    await tester.enterText(find.byType(TextFormField).first, '');

    // Tap the "Sign In" button
    await tester.tap(find.text('Sign In'));
    await tester.pump();
    //verify error message
    expect(find.text('Please enter your email'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'haje@nyoko.com');

    await tester.enterText(find.byType(TextFormField).last, '');

    // Tap the "Sign In" button
    await tester.tap(find.text('Sign In'));
    await tester.pump();
    //verify error message
    expect(find.text('Please enter your password'), findsOneWidget);

    Finder formWidgetFinder = find.byType(Form);
    Form formWidget = tester.widget(formWidgetFinder) as Form;
    GlobalKey<FormState> formKey = formWidget.key as GlobalKey<FormState>;

    expect(formKey.currentState!.validate(), isFalse);
  });

  testWidgets('Login with Invalid Email and valid password',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: LoginScreen(),
    ));

    // Enter valid email and password
    await tester.enterText(find.byType(TextFormField).first, 'abc');
    await tester.enterText(find.byType(TextFormField).last, 'Qwert@132');

    // Tap the "Sign In" button
    await tester.tap(find.text('Sign In'));
    await tester.pump();
    //verify error messagex
    expect(find.text('Please enter a valid email address'), findsOneWidget);

    Finder formWidgetFinder = find.byType(Form);
    Form formWidget = tester.widget(formWidgetFinder) as Form;
    GlobalKey<FormState> formKey = formWidget.key as GlobalKey<FormState>;

    expect(formKey.currentState!.validate(), isFalse);
  });
  testWidgets('Login with valid Email and invalid password',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: LoginScreen(),
    ));

    // Enter valid email and password
    await tester.enterText(find.byType(TextFormField).first, 'abc@gm.co');
    await tester.enterText(find.byType(TextFormField).last, 'qw');

    // Tap the "Sign In" button
    await tester.tap(find.text('Sign In'));
    await tester.pump();
    //verify error messagex
    expect(find.text('Invalid password!'), findsOneWidget);

    Finder formWidgetFinder = find.byType(Form);
    Form formWidget = tester.widget(formWidgetFinder) as Form;
    GlobalKey<FormState> formKey = formWidget.key as GlobalKey<FormState>;

    expect(formKey.currentState!.validate(), isFalse);
  });
  testWidgets('Login with Right credentials', (WidgetTester tester) async {
    try {
      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => Authentication()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: const LoginScreen(),
          )));

      // Enter valid email and invalid password
      await tester.enterText(
          find.byType(TextFormField).first, 'hajra@nyoko.com');
      await tester.enterText(find.byType(TextFormField).last, 'Qwerty@123');

      Finder formWidgetFinder = find.byType(Form);
      Form formWidget = tester.widget(formWidgetFinder) as Form;
      GlobalKey<FormState> formKey = formWidget.key as GlobalKey<FormState>;

      expect(formKey.currentState!.validate(), isTrue);
    } catch (e) {
      fail(' unexpected $e');
    }
  });
}
