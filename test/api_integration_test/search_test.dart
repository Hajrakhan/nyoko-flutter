import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/backend/portfolio.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/backend/search.dart';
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
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:nyoko/models/user.dart';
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
  group('Search APIs', () {
    test('searchPhotographers() should return a List of SearchedModel',
        () async {
      final results = await SearchData().searchPhotographers('adam');
      print(results.toList());
      // Ensure the results are a list of SearchedModel
      expect(results, isA<List<SearchedModel>>());
    });

    test('getExplorePhotographers() should return a List of SearchedModel',
        () async {
      final results = await SearchData().getExplorePhotographers();

      // Ensure the results are a list of SearchedModel
      expect(results, isA<List<SearchedModel>>());
    });

    test('getFeaturedImages() should return a List of FileModel', () async {
      final results = await SearchData().getFeaturedImages();

      // Ensure the results are a list of FileModel
      expect(results, isA<List<FileModel>>());
    });
    test('searchUser() should return a List of SearchedUserModel', () async {
      final results = await SearchData().searchUser('user');

      // Ensure the results are a list of SearchedUserModel
      expect(results, isA<List<SearchedUserModel>>());
    });

    test('searchPhotographerUsername() should return a List of UserModel',
        () async {
      final results = await SearchData().searchPhotographerUsername('username');

      // Ensure the results are a list of UserModel
      expect(results, isA<List<UserModel>>());
    });

    test('getPhotographerProfileById() should return a PhotographerFullProfile',
        () async {
      final profile = await SearchData().getPhotographerProfileById(2);

      // Ensure the result is a PhotographerFullProfile
      expect(profile, isA<PhotographerFullProfile>());
    });
  });
}
