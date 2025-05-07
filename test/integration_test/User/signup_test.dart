import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/auth/models/signup.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:localstorage/localstorage.dart';
import 'package:http/http.dart' as http;
import 'package:nyoko/backend/auth.dart';
import 'package:faker/faker.dart';
import 'dart:io';

Future<Map<String, dynamic>> loadTestData() async {
  final file = File('test/integration_test/test_data.json');
  final jsonString = await file.readAsString();
  final Map<String, dynamic> jsonData = jsonDecode(jsonString);
  return jsonData;
}
Future<void> updateJsonFileWithId(int id) async {
  try {
    // Step 1: Define the file path directly
    final filePath = r'test\integration_test\test_data.json';

    // Step 2: Read the JSON file
    final file = File(filePath);
    if (!file.existsSync()) {
      print("File does not exist at $filePath");
      return;
    }

    // Read the file content
    final jsonString = await file.readAsString();
    final Map<String, dynamic> jsonData = jsonDecode(jsonString);

    // Step 3: Ensure the passed `id` is not null
    if (id!= null) {
      // Step 4: Add `id` to the signup object in JSON
      jsonData['signup']['id'] = id;
    } else {
      print("ID is null or empty");
      return;
    }

    // Step 5: Write the updated JSON data back to the file
    final updatedJsonString = jsonEncode(jsonData);
    await file.writeAsString(updatedJsonString);
    print('Successfully updated testdata.json');
  } catch (e) {
    print("Error: $e");
  }
}
class Authentication {
  static const String baseUrl = 'https://stage.nyoko.com/api/v1';

  // Function to log in and retrieve OTP
  static Future<String?> loginAndRetrieveOtp(String username) async {
    // Log in with the provided credentials
    final loginResponse = await http.post(
      Uri.parse('$baseUrl/auth/jwt/create'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(
          {'email': 'testadmin@nyoko.com', 'password': 'Pass@Pass1'}),
    );

    if (loginResponse.statusCode == 200) {
      final loginData = jsonDecode(loginResponse.body);
      final accessToken = loginData['access'];
      // If login is successful, retrieve the OTP
      final otpResponse = await http.get(
        Uri.parse(
            '$baseUrl/settings/test/otp?username=$username&type=verification'),
        headers: {
          'Authorization': 'Bearer $accessToken'
        }, // Adjust headers if needed
      );

      if (otpResponse.statusCode == 200) {
        final otpData = jsonDecode(otpResponse.body);
        return otpData['otp'];
      } else {
        print('Failed to retrieve OTP: ${otpResponse.reasonPhrase}');
        return null;
      }
    } else {
      print('Failed to log in: ${loginResponse.reasonPhrase}');
      return null;
    }
  }
}

void main() async {
  // Load environment variables
  await dotenv.load(fileName: '.env');
  final testData = await loadTestData();
  final signupData = testData['signup'];

  test('signUp() should sign up a user and verify OTP', () async {
    
    // Define the signup model
    final signupModel = SignupModel(
      fullName: signupData['fullName'],
      username: signupData['username'],
      email: signupData['email'],
      password: signupData['password'],
    );
    // Sign up the user using the Auth.signUp method
    final signUpResponse = await Auth.signUp(signupModel);

    // Check sign up response
    expect(signUpResponse.statusCode, 201); // Ad
    if (signUpResponse.statusCode == 201) {
      String username = signupData['username']; // Example username
      String? otp = await Authentication.loginAndRetrieveOtp(username);
      if (otp != null) {
        final verifyResponse = await Auth.verifyEmail(signupModel.email, otp);
        print (verifyResponse);
        expect(verifyResponse, 'success');
        final LocalStorage storage = LocalStorage('nyoko');
        await Auth.login(signupModel.email, signupModel.password, 'password');
        final responseme = await Auth.me();
        expect(responseme, 200, reason: 'User Data Retrieved Successfully');
        var id = storage.getItem('id');
        updateJsonFileWithId(id);
      } else {
        print('Failed to retrieve OTP.');
      }
    } else {
      fail('Failed to sign up: ${signUpResponse.reasonPhrase}');
    }
  });
  // Example usage of loginAndRetrieveOtp

  test('signUp() should give error if last name not entered  ', () async {
    final faker = Faker();
    // Define the signup model
    final signupModel = SignupModel(
      fullName: 'test',
      username: faker.internet.userName(),
      email: faker.internet.email(),
      password: faker.internet.password(),
    );
    // Sign up the user using the Auth.signUp method
    final signUpResponse = await Auth.signUp(signupModel);
    // Check sign up response
    expect(signUpResponse.statusCode, 400); // Ad 
  });
   test('signUp() should give error if email format is invalid', () async {
    // Define the signup model
    final signupModel = SignupModel(
      fullName: faker.person.name(),
      username: faker.internet.userName(),
      email: 'testkhajastarandom',
      password: faker.internet.password(),
    );
    // Sign up the user using the Auth.signUp method
    final signUpResponse = await Auth.signUp(signupModel);
    // Check sign up response
    expect(signUpResponse.statusCode, 400); // Ad 
  });
  test('signUp() should give error if email already exists', () async {
    // Define the signup model
    final signupModel = SignupModel(
      fullName: faker.person.name(),
      username: faker.internet.userName(),
      email: 'khajestazainab@gmail.com',
      password: faker.internet.password(),
    );
    // Sign up the user using the Auth.signUp method
    final signUpResponse = await Auth.signUp(signupModel);
    // Check sign up response
    expect(signUpResponse.statusCode, 400); 
  });
  test('signUp() should give error if username already exists', () async {
    // Define the signup model
    final signupModel = SignupModel(
      fullName: faker.person.name(),
      username: signupData['username'],
      email: faker.internet.email(),
      password: faker.internet.password(),
    );
    // Sign up the user using the Auth.signUp method
    final signUpResponse = await Auth.signUp(signupModel);
    // Check sign up response
    expect(signUpResponse.statusCode, 400); 
  });
  test('signUp() should give error if username is less than 8 digits', () async {
    // Define the signup model
    final signupModel = SignupModel(
      fullName: faker.person.name(),
      username: '123',
      email: faker.internet.email(),
      password: faker.internet.password(),
    );
    // Sign up the user using the Auth.signUp method
    final signUpResponse = await Auth.signUp(signupModel);
    // Check sign up response
    expect(signUpResponse.statusCode, 400); 
  });
  test('signUp() should give error if password is in invalid format', () async {
    // Define the signup model
    final signupModel = SignupModel(
      fullName: faker.person.name(),
      username: faker.internet.userName(),
      email: faker.internet.email(),
      password: '1234',
    );
    // Sign up the user using the Auth.signUp method
    final signUpResponse = await Auth.signUp(signupModel);
    // Check sign up response
    expect(signUpResponse.statusCode, 400); 
  });
   test('signUp() should give error in case of empty fields', () async {
    // Define the signup model
    final signupModel = SignupModel(
      fullName: faker.person.name(),
      username: faker.internet.userName(),
      email: faker.internet.email(),
      password: '1234',
    );
    // Sign up the user using the Auth.signUp method
    final signUpResponse = await Auth.signUp(signupModel);
    // Check sign up response
    expect(signUpResponse.statusCode, 400); 
  });
}
