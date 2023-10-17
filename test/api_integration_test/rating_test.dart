import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/backend/portfolio.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/models/dropboxFile.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/portfolio.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:web_socket_channel/io.dart';

void main() {
  const userId = 81, bookingId = 'Qwerty@123';
  setUp(() async {
    await dotenv.load(fileName: '.env');
    const email = 'hajra@nyoko.com';
    const password = 'Qwerty@123';
    final responseLogin = await Auth.login(email, password);
    expect(responseLogin, 200);
  });
  group('Profile APIs', () {
    test('getReviewByUserId() should return a List of reviews', () async {
      final response = await BookingReviwsData.getReviewsByUserId(81);
      print(response.toList());
      // ignore: unnecessary_type_check
      expect(response.every((element) => element is Review), true);
    });

    test('postReview() should return a List of reviews', () async {
      final payload = CreateReview(
          bookingId: 59,
          userId: 81,
          photographerId: 76,
          rating: 2,
          review: 'good');
      final response = await BookingReviwsData.postReview(payload);
      // ignore: unnecessary_type_check
      expect(response, 201);
    });

    test('getReviewByBookingId() should return a List of reviews', () async {
      final response = await BookingReviwsData.getReviewsByBookingId(59);
      // ignore: unnecessary_type_check
      expect(response.every((element) => element is Review), true);
    });
  });
}
