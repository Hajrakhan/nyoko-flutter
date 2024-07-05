import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/models/notification.dart';
import 'package:web_socket_channel/io.dart';

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group("Test Notifications", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
    });

    test("Get Notifications", () async {
      final notifications = await Notifications().getNotifications();
      expect(notifications, isA<List<NotificationModel>>(),
          reason: "Valid Notifications");
    });

    test("Mark All as Read", () async {
      final response = await Notifications().markAllAsRead();
      expect(response, isA<bool>(), reason: "Valid Response");
    });

    test("connect to socket", () async {
      final socket = await Notifications().getNewNotifications();
      expect(socket, isA<IOWebSocketChannel>(), reason: "Valid Socket");
    });

    test("Mark Notification as Read", () async {
      final notifications = await Notifications().getNotifications();
      final response =
          await Notifications().markNotificationAsRead(notifications[0].id);
      expect(response, isA<bool>(), reason: "Valid Response");
    });
  });
}
