import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/utils/api.dart';
import 'package:localstorage/localstorage.dart';
// ignore: depend_on_referenced_packages
import 'package:timezone/timezone.dart';

//refresh the token
Future<void> refreshToken() async {
  final LocalStorage storage = LocalStorage('nyoko');
  final token = storage.getItem('refreshToken');
  if (token != null) {
    final response = await ApiWrapper.post(
      '/auth/refresh',
      headers: {'Content-Type': 'application'},
      body: {'token': token},
    );
    if (response.statusCode == 200) {
      final data = response.body;
      storage.setItem('token', data);
    } else {
      throw Exception('Failed to refresh token');
    }
  } else {
    throw Exception('No token found');
  }
}

//verify the token
Future<void> verifyToken() async {
  final LocalStorage storage = LocalStorage('nyoko');
  final token = storage.getItem('token');
  if (token != null) {
    final response = await ApiWrapper.post(
      '/auth/verify',
      headers: {'Content-Type': 'application'},
      body: {'token': token},
    );
    if (response.statusCode == 200) {
      final data = response.body;
      storage.setItem('token', data);
    } else {
      throw Exception('Failed to verify token');
    }
  } else {
    throw Exception('No token found');
  }
}

//convrt month number to month name
String monthName(int month) {
  switch (month) {
    case 1:
      return 'January';
    case 2:
      return 'February';
    case 3:
      return 'March';
    case 4:
      return 'April';
    case 5:
      return 'May';
    case 6:
      return 'June';
    case 7:
      return 'July';
    case 8:
      return 'August';
    case 9:
      return 'September';
    case 10:
      return 'October';
    case 11:
      return 'November';
    case 12:
      return 'December';
    default:
      return 'January';
  }
}

//time ago
String timeAgo(DateTime? date) {
  final difference = DateTime.now().difference(date!);
  if (difference.inDays > 365) {
    final years = (difference.inDays / 365).floor();
    return '$years year${years > 1 ? 's' : ''} ago';
  } else if (difference.inDays > 30) {
    final months = (difference.inDays / 30).floor();
    return '$months month${months > 1 ? 's' : ''} ago';
  } else if (difference.inDays > 0) {
    return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
  } else if (difference.inHours > 0) {
    return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
  } else if (difference.inMinutes > 0) {
    return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
  } else if (difference.inSeconds > 0) {
    return '${difference.inSeconds} second${difference.inSeconds > 1 ? 's' : ''} ago';
  } else {
    return 'just now';
  }
}

//price formatter
String priceFormatter(int price) {
  final formatter = NumberFormat('#,###');
  return formatter.format(price);
}

void sendPushNotification(NotificationModel notification) async {
  final notificationPush = FlutterLocalNotificationsPlugin();
  final Location location = getLocation('Asia/Karachi');
  final TZDateTime dateTime = TZDateTime.now(location);
  notificationPush.show(
    notification.id,
    notification.title,
    notification.description,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'channel id',
        'channel name',
        largeIcon: DrawableResourceAndroidBitmap('app_icon'),
        importance: Importance.max,
        priority: Priority.high,
        ongoing: false,
        autoCancel: false,
        playSound: true,
        enableVibration: true,
        icon: 'app_icon',
        styleInformation: BigTextStyleInformation(''),
      ),
    ),
  );
}
