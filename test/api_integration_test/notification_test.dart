import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/notifications.dart';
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
  group('Notification APIs', () {
    var chatId;
    test('verify get new notification', () async {
      final response = await Notifications().getNewNotifications();

      // ignore: unnecessary_type_check
      expect(response, isA<IOWebSocketChannel>());
    });

    test('verify get notification', () async {
      final response = await Notifications().getNotifications();
      // ignore: unnecessary_type_check
      expect(response.every((element) => element is NotificationModel), true);
    });

    test('verify markAllAsRead', () async {
      final response = await Notifications().markAllAsRead();

      // ignore: unnecessary_type_check
      expect(response, true);
    });

    test('delete Notifications', () async {
      // final response = await ChatController().createChat(76, 81);

      final response = await Notifications().deleteNotifications();

      // ignore: unnecessary_type_check
      expect(response, true);
    });
  });
}
