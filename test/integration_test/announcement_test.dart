import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/announcements.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/models/announcement.dart';

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group("Test Anouncements", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
    });

    test("Get Anouncements", () async {
      final anouncements = await AnnouncementsData.getAnnouncements();
      expect(anouncements, isA<List<AnnouncementModel>>(),
          reason: "Valid Anouncements");
    });
  });
}
