import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/common.dart';
import 'package:nyoko/models/contactus.dart';
import 'package:nyoko/models/feedback.dart';
import 'package:nyoko/models/invite.dart';

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group("CommonFunctinalities", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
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

    test("sendFeedback", () async {
      final feedbackModel = FeedbackModel(
        name: "Test User",
        email: "abc@integration.com",
        message: "This is a test message",
        subject: "Test Subject",
      );

      final statusCode = await CommonFunctinalities.sendFeedback(feedbackModel);

      expect(statusCode, 201);
    });

    test("sendInvite", () async {
      final inviteModel = InviteModel(
        email: "invitee@nyoko.com",
      );

      final statusCode = await CommonFunctinalities.sendInvite(inviteModel);

      expect(statusCode, 201);
    });
  });
}
