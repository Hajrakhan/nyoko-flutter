import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/common.dart';
import 'package:nyoko/models/contactus.dart';
import 'package:nyoko/models/feedback.dart';
import 'package:nyoko/models/invite.dart';
Future<Map<String, dynamic>> loadTestData() async {
  final file = File('test/integration_test/test_data.json');
  final jsonString = await file.readAsString();
  final Map<String, dynamic> jsonData = jsonDecode(jsonString);
  return jsonData;
}

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group("CommonFunctinalities", () {
    setUp(() async {
      await Auth.logout();
      final testData = await loadTestData();
  final loginData = testData['olduser'];
          await Auth.login(loginData['email'], loginData['password'], false);
    });

    test("contactUs", () async {
      final contactUsModel = ContactUsModel(
        name: "Test User",
        email: "test@example.com",
        message: "This is a test message",
        subject: "Test Subject",
      );

      final statusCode = await CommonFunctinalities.contactUs(contactUsModel);

      expect(statusCode, 201);
    });

    test("sendFeedback with correct data", () async {
      final feedbackModel = FeedbackModel(
        name: "Test User",
        email: "abc@integration.com",
        message: "This is a test message",
        subject: "Test Subject",
      );

      final statusCode = await CommonFunctinalities.sendFeedback(feedbackModel);

      expect(statusCode, 201);
    });
    
     test("sendFeedback with empty fields", () async {
      final feedbackModel = FeedbackModel(
        name: "",
        email: "",
        message: "",
        subject: "",
      );

      final statusCode = await CommonFunctinalities.sendFeedback(feedbackModel);

      expect(statusCode, 400);
    });

    test("sendInvite", () async {
      await Auth.logout();
       final testData = await loadTestData();
    final loginData = testData['olduser'];
    await Auth.login(loginData['email'], loginData['password'], false);
      final inviteModel = InviteModel(
        email: "invitee@nyoko.com",
      );

      final statusCode = await CommonFunctinalities.sendInvite(inviteModel);

      expect(statusCode, 201);
    });
    test("sendInvite to invalid email", () async {
      final inviteModel = InviteModel(
        email: "invitee",
      );

      final statusCode = await CommonFunctinalities.sendInvite(inviteModel);

      expect(statusCode, 400);
    });
    test("sendInvite to empty email", () async {
      final inviteModel = InviteModel(
        email: "invitee",
      );

      final statusCode = await CommonFunctinalities.sendInvite(inviteModel);

      expect(statusCode, 400);
    });
  });
}
