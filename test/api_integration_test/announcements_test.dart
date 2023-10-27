import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/announcements.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/models/announcement.dart';
import 'package:nyoko/models/notification.dart';
import 'package:web_socket_channel/io.dart';

void main() {
  setUp(() async {
    await dotenv.load(fileName: '.env');
    const email = 'hajra@nyoko.com';
    const password = 'Qwerty@123';
    final responseLogin = await Auth.login(email, password);
    expect(responseLogin, 200);
  });
  group('Announcements APIs', () {
    var chatId;
    test('verify get announcements', () async {
      final response = await AnnouncementsData.getAnnouncements();

      // ignore: unnecessary_type_check
      expect(response.every((element) => element is AnnouncementModel), true);
    });
  });
}
