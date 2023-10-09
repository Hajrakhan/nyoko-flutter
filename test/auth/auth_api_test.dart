import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/models/signup.dart';
import 'package:nyoko/screens/auth/login.dart';

//test login
Future<void> main() async {
  await dotenv.load(fileName: '.env');
  test('Login', () async {
    Auth auth = Auth();
    final response = await Auth.login('hajra@nyoko.com', 'Qwerty@123');
    //expect response to be 200
    expect(response, 200);
  });

  test('Signup', () async {
    final signup = SignupModel(
      fullName: 'John Doe',
      username: 'johdoe',
      email: 'abc@examp.com',
      password: 'Qwerty@123',
    );

    final statusCode = await Auth.signUp(signup);

    // Replace with the expected status code for successful signup
    expect(statusCode, equals(201));
  });

  test('forget Password', () async {
    String email = 'hajra@nyoko.com';

    final statusCode = await Auth.forgotPassword(email);

    // Replace with the expected status code for successful signup
    expect(statusCode, equals(204));
  });
}
