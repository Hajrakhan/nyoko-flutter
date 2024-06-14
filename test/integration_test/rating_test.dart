import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/models/photogapherProfile.dart';

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group("Rating", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('adam@nyoko.com', 'Pass@Pass2');
    });

    test("Review By user id", () async {
      final reviewByUserId =
          await BookingReviwsData.getPhotogrpaherUserReviewsByUserId(76);
      expect(reviewByUserId, isA<ReviewByUserId>(),
          reason: "Valid ReviewByUserId");
    });

    test("Reviews By Booking Id", () async {
      final reviews = await BookingReviwsData.getReviewsByBookingId(44);
      expect(reviews, isA<List<Review>>(), reason: "Valid Reviews");
    });
  });
}
