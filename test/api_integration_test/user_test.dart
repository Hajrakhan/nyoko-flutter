import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/backend/portfolio.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/backend/transactions.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/availibility.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/models/dropboxFile.dart';
import 'package:nyoko/models/file.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/portfolio.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/models/searched.dart';
import 'package:nyoko/models/searchedUser.dart';
import 'package:nyoko/models/topten.dart';
import 'package:nyoko/models/transection.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:nyoko/models/user.dart';
import 'package:web_socket_channel/io.dart';

void main() {
  const bookmarkedUserId = 76;
  setUp(() async {
    await dotenv.load(fileName: '.env');
    const email = 'hajra@nyoko.com';
    const password = 'Qwerty@123';
    final responseLogin = await Auth.login(email, password);
    expect(responseLogin, 200);
  });
  group('User APIs', () {
    test('getUserData() should return dynamic data', () async {
      final result = await UserData().getUserData(bookmarkedUserId);

      // Ensure the result is dynamic data
      expect(result, isA<String>());
    });
    test('getUserPortfolio() should return dynamic data', () async {
      final result = await UserData().getUserPortfolio(bookmarkedUserId);

      // Ensure the result is dynamic data
      expect(result, isA<String>());
    });

    test('bookmarkUser() should return a status code', () async {
      final result = await UserData().bookmarkUser(bookmarkedUserId);

      // Ensure the result is a status code
      expect(result, 201);
    });

    test('getBookmarkUser() should return a List of BookmarkedUserModel',
        () async {
      final results = await UserData().getBookmarkUser();

      // Ensure the results are a list of BookmarkedUserModel
      expect(results, isA<List<BookmarkedUserModel>>());
    });

    test('getProfileChecklist() should return dynamic data', () async {
      final result = await UserData().getProfileChecklist();

      // Ensure the result is dynamic data
      expect(result, isA<Map<String, dynamic>>());
    });

    // test('setAvailability() should return a status code 201', () async {
    //   final model = SetAvailibityModel(
    //       startDate: DateTime.parse("2024-04-03"),
    //       endDate: DateTime.parse(
    //           "2024-05-03")); // Create an instance of SetAvailibityModel
    //   final result = await UserData().setAvailability(model);

    //   // Ensure the result is a status code
    //   expect(result, 201);
    // });
  });
}
