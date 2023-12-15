import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/notification.dart';

//refresh the token
Future<int> refreshToken() async {
  final LocalStorage storage = LocalStorage('nyoko');
  final token = storage.getItem('refreshToken');
  if (token != null) {
    final response = await ApiWrapper.post(
      '/auth/jwt/refresh',
      headers: {'Content-Type': 'application'},
      body: {'token': token},
    );
    if (response.statusCode == 200) {
      final data = response.body;
      storage.setItem('token', data);
      return 200;
    } else {
      return response.statusCode;
    }
  } else {
    return 401;
  }
}

//verify the token
Future<int> verifyToken() async {
  final LocalStorage storage = LocalStorage('nyoko');
  final token = storage.getItem('token');
  if (token != null) {
    final response = await ApiWrapper.post(
      '/auth/jwt/verify',
      headers: {'Content-Type': 'application'},
      body: {'token': token},
    );
    if (response.statusCode == 200) {
      final data = response.body;
      storage.setItem('token', data);
      return 200;
    } else {
      return response.statusCode;
    }
  } else {
    return 401;
  }
}

//conver date time to 1 Jan 2021 12:00 AM and also have an option to show time only or date only
String dateTimeConverterWhole(DateTime date,
    {bool timeOnly = false, bool round = false, bool dateOnly = false}) {
  print(date);
  //if round is true then round the date to the next hour
  if (round) {
    date = DateTime(date.year, date.month, date.day, date.hour);
  }

  //time only format
  final formatterTimeonly = DateFormat('hh:mm a');

  final formatter = DateFormat('d MMM yyyy hh:mm a');
  if (dateOnly) {
    return dateConverter(date);
  } else if (timeOnly) {
    return formatterTimeonly.format(date);
  } else {
    return formatter.format(date);
  }
}

//coverter for date to 1 Jan 2021
String dateConverter(DateTime date) {
  final formatter = DateFormat('d MMM yyyy');
  return formatter.format(date);
}

String dateConverterdMMMYY(DateTime date) {
  final formatter = DateFormat('d MMM yy');
  return formatter.format(date);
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

//month name short
String monthNameShort(int month) {
  switch (month) {
    case 1:
      return 'Jan';
    case 2:
      return 'Feb';
    case 3:
      return 'Mar';
    case 4:
      return 'Apr';
    case 5:
      return 'May';
    case 6:
      return 'Jun';
    case 7:
      return 'Jul';
    case 8:
      return 'Aug';
    case 9:
      return 'Sept';
    case 10:
      return 'Oct';
    case 11:
      return 'Nov';
    case 12:
      return 'Dec';
    default:
      return 'Jan';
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
  notificationPush.show(
      notification.id,
      notification.title,
      notification.description,
      const NotificationDetails(
        android: AndroidNotificationDetails('channel id', 'channel name',
            largeIcon: DrawableResourceAndroidBitmap('app_icon'),
            importance: Importance.max,
            priority: Priority.high,
            ongoing: false,
            autoCancel: false,
            playSound: true,
            enableVibration: true,
            icon: 'app_icon',
            styleInformation: BigTextStyleInformation(''),
            actions: []),
      ),
      payload: notification.url);
}

Future<XFile> testCompressAndGetFile(XFile file, String targetPath) async {
  var result = await FlutterImageCompress.compressAndGetFile(
    file.path,
    targetPath,
    quality: 50,
    rotate: 180,
  );

  return result!;
}

//get month
