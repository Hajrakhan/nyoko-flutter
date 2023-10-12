import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/common.dart';
import 'package:nyoko/models/contactus.dart';
import 'package:nyoko/models/feedback.dart';
import 'package:nyoko/models/invite.dart';
import 'package:nyoko/screens/common/contact_us.dart';

void main() {
  setUp(() async {
    await dotenv.load(fileName: '.env');
    const email = 'hajra@nyoko.com';
    const password = 'Qwerty@123';
    final responseLogin = await Auth.login(email, password);
    expect(responseLogin, 200);
  });
  group('Common APIs', () {
    test('verify sendFeedback', () async {
      final model = FeedbackModel(
          name: "Hajra",
          email: "hajra@gmail.com",
          subject: "Test",
          message: "Test case");
      final response = await CommonFunctinalities.sendFeedback(model);

      // ignore: unnecessary_type_check
      expect(response, 201);
    });

    test('verify contactUs', () async {
      final model = ContactUsModel(
          name: "Hajra",
          email: "Hajra@gmail.com",
          subject: "Test contact us",
          message: "Test message");
      final response = await CommonFunctinalities.contactUs(model);

      // ignore: unnecessary_type_check
      expect(response, 201);
    });

    test('verify inviteOthers', () async {
      final model = InviteModel(email: "Hajrakhan025@gmail.com");
      final response = await CommonFunctinalities.sendInvite(model);

      // ignore: unnecessary_type_check
      expect(response, 201);
    });
  });
}
