import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/portfolio.dart';
import 'package:nyoko/models/template.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/settings/account_settings/blocked_model.dart';

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });
  group('Get User Data tests', () {
    test('UserData() with valid user ID should return a UserModel', () async {
      const int validUserId = 266; // Example valid user ID
      final UserModel user = await UserData().getUserData(validUserId);
      expect(user, isA<UserModel>(), reason: 'Valid User Data Retrieved');
      expect(user.id, validUserId, reason: 'Correct User ID');
    });

    test('UserData() with non-existing user ID should throw an exception',
        () async {
      const int nonExistingUserId = 9999; // Example non-existing user ID
      expect(() async => await UserData().getUserData(nonExistingUserId),
          throwsException);
    });

    test('UserData() with negative user ID should throw an exception',
        () async {
      const int negativeUserId = -1; // Example negative user ID
      expect(() async => await UserData().getUserData(negativeUserId),
          throwsException);
    });

    test('UserData() should handle server errors gracefully', () async {
      const int serverErrorUserId =
          500; // Example ID that triggers a server error
      expect(() async => await UserData().getUserData(serverErrorUserId),
          throwsException);
    });
  });
  group('Get User Portfolio tests', () {
    test(
        'UserData.getUserPortfolio() with valid user ID should return a PortfolioImage',
        () async {
      const int validUserId = 76; // Example valid photographer user ID
      final List<PortfolioImage> portfolio =
          await UserData().getUserPortfolio(validUserId);
      expect(portfolio, isA<List<PortfolioImage>>(), reason: 'Valid Portfolio');
    });

    test(
        'UserData().getUserPortfolio() with negative user ID should throw an exception',
        () async {
      const int negativeUserId = -1; // Example negative user ID
      expect(() async => await UserData().getUserPortfolio(negativeUserId),
          throwsException);
    });
  });
  group('Get Blocked Users tests', () {
    setUp(() async {
      await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
    });
    test(
        'UserData().getBlockedUsers() should return a Future<List<BlockedModel>>',
        () async {
      final Future<List<BlockedModel>> blockedUsers =
          UserData().getBlockedUsers();
      expect(blockedUsers, isA<Future<List<BlockedModel>>>(),
          reason: 'Blocked Users Retrieved');
    });
    test("Block a user", () async {
      const int userId = 76; // Example valid user ID
      await UserData().unblockUser(userId);
      final int response = await UserData().blockUser(userId);
      expect(response, 201, reason: 'User Blocked');
      final List<BlockedModel> blockedUsers =
          await UserData().getBlockedUsers();
      expect(blockedUsers, isA<List<BlockedModel>>(),
          reason: 'Blocked Users Retrieved');
      final bool isBlocked =
          blockedUsers.any((element) => element.blockedUser?.id == userId);
      expect(isBlocked, true, reason: 'User is Blocked');
      await UserData().unblockUser(userId);
      //unblock the user
    });

    test("Unblock a user", () async {
      const int userId = 76; // Example valid user ID
      await UserData().blockUser(userId);
      final int response = await UserData().unblockUser(userId);
      expect(response, 200, reason: 'User Unblocked');
      final List<BlockedModel> blockedUsers =
          await UserData().getBlockedUsers();
      expect(blockedUsers, isA<List<BlockedModel>>(),
          reason: 'Blocked Users Retrieved');
      final bool isBlocked =
          blockedUsers.any((element) => element.blockedUser?.id == userId);
      expect(isBlocked, false, reason: 'User is Unblocked');
    });
  });

  group("Test report user", () {
    setUp(() async {
      await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
    });

    test("Report a user", () async {
      final int response = await UserData().reportUser(
        title: 'Test Report',
        againstUser: 76,
        detail: 'Test Report Detail',
        templateId: 1,
      );
      expect(response, 201, reason: 'User Reported');
    });

    test("Report a user with invalid template ID", () async {
      final int response = await UserData().reportUser(
        title: 'Test Report',
        againstUser: 76,
        detail: 'Test Report Detail',
        templateId: 9999,
      );
      expect(response, 500, reason: 'Invalid Template ID');
    });

    test("Report a user with invalid user ID", () async {
      List<Template> templates = await UserData().getTemplates();
      final int templateId = templates[0].id!;
      final int response = await UserData().reportUser(
        title: 'Test Report',
        againstUser: 9999,
        detail: 'Test Report Detail',
        templateId: templateId,
      );
      expect(response, 500, reason: 'Invalid User ID');
    });

    test("Report a user with invalid title", () async {
      final int response = await UserData().reportUser(
        title: '',
        againstUser: 76,
        detail: 'Test Report Detail',
        templateId: 1,
      );
      expect(response, 400, reason: 'Invalid Title');
    });

    test("Get Templates for Report", () async {
      final List<Template> templates = await UserData().getTemplates();
      expect(templates, isA<List<Template>>(),
          reason: 'Report Templates Retrieved');
    });
  });

  group("Save Photographer", () {
    setUp(() async {
      await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
    });
    test("Get saved photographers", () async {
      final List<BookmarkedUserModel> savedPhotographers =
          await UserData().getBookmarkUser();
      expect(savedPhotographers, isA<List<BookmarkedUserModel>>(),
          reason: 'Saved Photographers Retrieved');
    });
    test("Save a photographer toogle", () async {
      List<BookmarkedUserModel> savedPhotographers =
          await UserData().getBookmarkUser();
      bool isSaved =
          savedPhotographers.any((element) => element.bookmarkedUser?.id == 76);
      if (isSaved) {
        await UserData().bookmarkUser(76);
      }
      final int response = await UserData().bookmarkUser(76);
      expect(response, 200, reason: 'Photographer Saved');
      savedPhotographers = await UserData().getBookmarkUser();
      expect(savedPhotographers, isA<List<BookmarkedUserModel>>(),
          reason: 'Saved Photographers Retrieved');
      isSaved =
          savedPhotographers.any((element) => element.bookmarkedUser?.id == 76);
      expect(isSaved, true, reason: 'Photographer is Saved');
      //remove the photographer
      await UserData().bookmarkUser(76);
    });
  });

  group("Checklist", () {
    setUp(() async {
      await Auth.login('adam@gmail.com', 'Pass@Pass2');
    });
    test("Get Checklist", () async {
      final dynamic checklist = await UserData().getProfileChecklist();
      expect(checklist, isA<dynamic>(), reason: 'Checklist Retrieved');
      //expect this data
      // {
      //     "booking_item_exists": true,
      //     "portfolio_exists": true,
      //     "profile_completed": true,
      //     "profile_completion_percentage": 100
      // }
      //just check data format value doesn't matter
      expect(checklist['booking_item_exists'], isA<bool>());
      expect(checklist['portfolio_exists'], isA<bool>());
      expect(checklist['profile_completed'], isA<bool>());
      expect(checklist['profile_completion_percentage'], isA<int>());
    });
  });
}
