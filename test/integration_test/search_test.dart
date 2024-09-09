import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group("Search", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
    });

    test("Search User", () async {
      final users = await SearchData().searchUser('alif');
      expect(users, isA<List<SearchedUserModel>>(), reason: "Valid Users");
    });

    test("Search Photographer by name", () async {
      final users = await SearchData().searchPhotographerUsername('adam');
      expect(users, isA<List<UserModel>>(), reason: "Valid Users");
    });

    test("Get Photographer by id", () async {
      final users = await SearchData().getPhotographerProfileById(76);
      expect(users, isA<PhotographerFullProfile>(), reason: "Valid User");
    });
  });
}
