import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/auth/screens/signup_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Sign up with Empty email password username or full name',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: SignUpScreen(),
    ));

    Finder formWidgetFinder = find.byType(Form);
    Form formWidget = tester.widget(formWidgetFinder) as Form;
    GlobalKey<FormState> formKey = formWidget.key as GlobalKey<FormState>;

    expect(formKey.currentState!.validate(), isFalse);
  });

  testWidgets('Sign up with valid credentials', (WidgetTester tester) async {
    try {
      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => Authentication()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: const SignUpScreen(),
          )));

      // Enter valid email and invalid password
      await tester.enterText(
          find.byKey(const Key('Full Name')).first, 'hajra khan');
      await tester.enterText(find.byKey(const Key('Email')), 'hajra@nyoko.com');
      await tester.enterText(find.byKey(const Key('Username')), 'Hajra123');
      await tester.enterText(
          find.byKey(const Key('Password')).last, 'Qwerty@123');

      Finder formWidgetFinder = find.byType(Form);
      Form formWidget = tester.widget(formWidgetFinder) as Form;
      GlobalKey<FormState> formKey = formWidget.key as GlobalKey<FormState>;

      expect(formKey.currentState!.validate(), isTrue);
    } catch (e) {
      fail(' unexpected $e');
    }
  });

  testWidgets('Sign up with invalid name', (WidgetTester tester) async {
    try {
      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => Authentication()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: const SignUpScreen(),
          )));

      // Enter valid email and invalid password
      await tester.enterText(find.byKey(const Key('Full Name')).first, 'hajra');
      await tester.enterText(find.byKey(const Key('Email')), 'hajra@nyoko.com');
      await tester.enterText(find.byKey(const Key('Username')), 'Hajra123');
      await tester.enterText(
          find.byKey(const Key('Password')).last, 'Qwerty@123');

      Finder formWidgetFinder = find.byType(Form);
      Form formWidget = tester.widget(formWidgetFinder) as Form;
      GlobalKey<FormState> formKey = formWidget.key as GlobalKey<FormState>;

      expect(formKey.currentState!.validate(), isFalse);
    } catch (e) {
      fail(' unexpected $e');
    }
  });

  testWidgets('Sign up with invalid email', (WidgetTester tester) async {
    try {
      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => Authentication()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: const SignUpScreen(),
          )));

      // Enter valid email and invalid password
      await tester.enterText(
          find.byKey(const Key('Full Name')).first, 'hajra khan');
      await tester.enterText(find.byKey(const Key('Email')), 'hajracom');
      await tester.enterText(find.byKey(const Key('Username')), 'Hajra123');
      await tester.enterText(
          find.byKey(const Key('Password')).last, 'Qwerty@123');

      Finder formWidgetFinder = find.byType(Form);
      Form formWidget = tester.widget(formWidgetFinder) as Form;
      GlobalKey<FormState> formKey = formWidget.key as GlobalKey<FormState>;

      expect(formKey.currentState!.validate(), isFalse);
    } catch (e) {
      fail(' unexpected $e');
    }
  });

  testWidgets('Sign up with invalid username', (WidgetTester tester) async {
    try {
      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => Authentication()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: const SignUpScreen(),
          )));

      await tester.enterText(
          find.byKey(const Key('Full Name')).first, 'hajra khan');
      await tester.enterText(
          find.byKey(const Key('Email')), 'hajra@noyoko.com');
      await tester.enterText(find.byKey(const Key('Username')), 'Hajr');
      await tester.enterText(
          find.byKey(const Key('Password')).last, 'Qwerty@123');

      Finder formWidgetFinder = find.byType(Form);
      Form formWidget = tester.widget(formWidgetFinder) as Form;
      GlobalKey<FormState> formKey = formWidget.key as GlobalKey<FormState>;

      expect(formKey.currentState!.validate(), isFalse);
    } catch (e) {
      fail(' unexpected $e');
    }
  });

  testWidgets('Sign up with invalid password', (WidgetTester tester) async {
    try {
      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => Authentication()),
          ],
          child: MaterialApp(
            builder: EasyLoading.init(),
            home: const SignUpScreen(),
          )));

      await tester.enterText(
          find.byKey(const Key('Full Name')).first, 'hajra khan');
      await tester.enterText(
          find.byKey(const Key('Email')), 'hajra@noyoko.com');
      await tester.enterText(find.byKey(const Key('Username')), 'Hajra12345');
      await tester.enterText(find.byKey(const Key('Password')).last, 'Qwe');

      Finder formWidgetFinder = find.byType(Form);
      Form formWidget = tester.widget(formWidgetFinder) as Form;
      GlobalKey<FormState> formKey = formWidget.key as GlobalKey<FormState>;

      expect(formKey.currentState!.validate(), isFalse);
    } catch (e) {
      fail(' unexpected $e');
    }
  });
}
