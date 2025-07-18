import 'dart:convert';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:http/http.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:http/http.dart' as http;
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/portfolio.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/backend/transactions.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'dart:io';
import 'package:nyoko/splash/auth_controller.dart';

Future<Map<String, dynamic>> loadTestData() async {
  final file = File('test/integration_test/test_data.json');
  final jsonString = await file.readAsString();
  final Map<String, dynamic> jsonData = jsonDecode(jsonString);
  return jsonData;
}

class Approval {
  static const String baseUrl = 'https://api.nyoko.com/api/v1';

  // Function to log in and retrieve OTP
  static Future<Map<String, dynamic>?> loginAndApproveDisapporve(
      String username, bool approval) async {
    await Auth.logout();
    // Log in with the provided credentials
    final loginResponse = await http.post(
      Uri.parse('$baseUrl/auth/jwt/create'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(
          {'email': 'testadmin@nyoko.com', 'password': 'Pass@Pass1'}),
    );

    if (loginResponse.statusCode == 200) {
      final loginData = jsonDecode(loginResponse.body);
      final accessToken = loginData['access'];
      // If login is successful, retrieve the OTP
      final approvalresponse = await http.post(
        Uri.parse('$baseUrl/settings/test/approve-photographer/'),

        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        }, // Adjust headers if needed
        body: jsonEncode({
          'username': username, // Add your key-value pairs here
          'approved': approval,
          // Add more parameters as needed
        }),
      );

      if (approvalresponse.statusCode == 200) {
        final requestData = jsonDecode(approvalresponse.body);
        return requestData;
      } else {
        print('Failed to retrieve OTP: ${approvalresponse.reasonPhrase}');
        return null;
      }
    } else {
      print('Failed to log in: ${loginResponse.reasonPhrase}');
      return null;
    }
  }
}

void main() async {
  // Load environment variables
  await dotenv.load(fileName: '.env');

  test('Request disapprove', () async {
    Auth.logout();
    final testData = await loadTestData();
    final signupData = testData['signup'];
    await Auth.login(signupData['email'], signupData['password'], 'user');
    final sendapprovalrequest = await Profile.becomeAPhotographer();
    expect(sendapprovalrequest, 'success');
    final approval =
        await Approval.loginAndApproveDisapporve(signupData['username'], false);
    expect(approval?['status'], 'success');
  });
  // Example usage of loginAndRetrieveOtp

  test('Approve Request and check dashboard,checklist ', () async {
    Auth.logout();
    final testData = await loadTestData();
    final signupData = testData['signup'];
    await Auth.login(signupData['email'], signupData['password'], 'user');
    final sendapprovalrequest = await Profile.becomeAPhotographer();
    expect(sendapprovalrequest, 'You have already requested for approval');
    final approval =
        await Approval.loginAndApproveDisapporve(signupData['username'], true);
    expect(approval?['status'], 'success');
    Auth.logout();
    await Auth.login(signupData['email'], signupData['password'], 'user');

    final checklistupdate = await UserData().getProfileChecklist();
    print(checklistupdate);
    expect(checklistupdate['profile_completion_percentage'], 100);
    expect(checklistupdate['booking_item_exists'], true);
    expect(checklistupdate['portfolio_exists'], true);
    expect(checklistupdate['profile_completed'], true);
  });
  test('Updating currency should be updated on dashboard, revenue screen ',
      () async {
    Auth.logout();
    final testData = await loadTestData();
    final loginData = testData['signup'];
    await Auth.login(loginData['email'], loginData['password'], 'user');

    // Check that each expected key is present in the profile
    final int responseStatusCode =
        await Profile.updateCurrency(loginData['newcurrency']);
    // Assert
    expect(responseStatusCode, 200,
        reason: 'Currency should be updated successfully');

    final profile = await Profile.getDashboardData();
    expect(profile?.currency, loginData['newcurrency']);

    final revenue = await TransactionsBe.payments();
    expect(revenue.currency, loginData['newcurrency']);
    expect(revenue.total, 0);
    await Profile.updateCurrency(loginData['defaultcurrency']);
  });
  test('Approved user should get visible in search ', () async {
    final testData = await loadTestData();
    Get.put(AuthController());
    Get.lazyPut(() => AuthController());
    final loginData = testData['signup'];
    await Auth.login(loginData['email'], loginData['password'], 'user');
    final users =
        await SearchData().searchPhotographerUsername(loginData['username']);
    print(users);
    final hasUser = users.any((user) => user.username == loginData['username']);
    // Assert that the user is present in the list
    expect(hasUser, isTrue,
        reason:
            'User with username ${loginData['username']} should be in the list');
  });

  test(
      'Deleting packages should change checklist percentage, and make photographer unavailable on search ',
      () async {
    Get.put(AuthController());
    Get.lazyPut(() => AuthController());
    Auth.logout();
    final testData = await loadTestData();
    final loginData = testData['signup'];
    await Auth.login(loginData['email'], loginData['password'], 'user');
    final packages = await Bookings().getMyPackages();
    // Step 2: Iterate over the packages and delete each one by its ID
    for (var package in packages) {
      final id = package.bookingItem
          ?.id; // Adjust this based on the actual structure of your package object
      if (id != null) {
        final delResponse = await Bookings().deleteBookingItem(id);

        // Optionally, check the response to ensure deletion was successful
        print('Deleted package with ID $id: $delResponse');
      } else {
        print('Package ID is null');
      }
    }
    final checklistupdate = await UserData().getProfileChecklist();
    expect(checklistupdate['profile_completion_percentage'], 75);
    expect(checklistupdate['booking_item_exists'], false);
    expect(checklistupdate['portfolio_exists'], true);
    expect(checklistupdate['profile_completed'], true);

    final users =
        await SearchData().searchPhotographerUsername(loginData['username']);
    expect(users, [], reason: 'No matching users found');
    final userPortfolio = await UserData().getUserPortfolio(loginData['id']);
    List<int> portfolioIds = [];

    // Extract portfolio item IDs
    for (var portfolioItem in userPortfolio) {
      if (portfolioItem.id != null) {
        portfolioIds.add(portfolioItem.id!);
      }
    }
    List<String> portfolioIdsStringList =
        portfolioIds.map((id) => id.toString()).toList();
    final CreateBookingItem data = CreateBookingItem(
      name: "Test Package",
      description: "Test Package Description",
      price: "1000",
      catagoryId: 1,
      time: 1,
      locations: [70],
      photos: "Test Photos",
      coverImage: "assets/onboard1.png",
      portfolioImages: portfolioIdsStringList,
    );

    final response = await Bookings().createnewBookingItem(data, null);
    expect(response, 201, reason: "Package Creation Failed");
    final checklistupdated = await UserData().getProfileChecklist();
    expect(checklistupdated['profile_completion_percentage'], 100);
    expect(checklistupdated['booking_item_exists'], true);
    expect(checklistupdated['portfolio_exists'], true);
    expect(checklistupdated['profile_completed'], true);
  });
  test(
    'Deleting portfolio images should change checklist percentage, and make photographer unavailable on search',
    () async {
      Get.put(AuthController());
      Get.lazyPut(() => AuthController());
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['signup'];

      // Log execution time for debugging
      final loginStart = DateTime.now();
      await Auth.login(loginData['email'], loginData['password'], true);
      print(
          "Login time: ${DateTime.now().difference(loginStart).inSeconds} seconds");

      // Get the initial portfolio
      final portfolioStart = DateTime.now();
      List<PortfolioImage> initialPortfolioList =
          await Portfolio.getPortfolio();
      print(
          "Portfolio fetch time: ${DateTime.now().difference(portfolioStart).inSeconds} seconds");

      // Delete all portfolios in parallel
      await Future.wait(initialPortfolioList.map((portfolio) async {
        try {
          await Portfolio.deletePortfolio(portfolio.id!);
        } catch (e) {
          print("Error deleting portfolio ${portfolio.id}: $e");
        }
      }));

      // Check profile checklist update
      final checklistStart = DateTime.now();
      final checklistupdate = await UserData().getProfileChecklist();
      print(
          "Checklist fetch time: ${DateTime.now().difference(checklistStart).inSeconds} seconds");

      expect(checklistupdate['profile_completion_percentage'], 75);
      expect(checklistupdate['booking_item_exists'], true);
      expect(checklistupdate['portfolio_exists'], false);
      expect(checklistupdate['profile_completed'], true);

      // Search photographer
      final searchStart = DateTime.now();
      final users =
          await SearchData().searchPhotographerUsername(loginData['username']);
      print(
          "Search execution time: ${DateTime.now().difference(searchStart).inSeconds} seconds");

      expect(users, [], reason: 'No matching users found');

      // Add portfolio images
      for (int i = 1; i <= 10; i++) {
        String path = 'assets/onboard$i.png'; // Adjust the path for each image
        var response = await Portfolio.addPortfolio(path);
        expect(response, isA<StreamedResponse>(),
            reason: "Valid Response for image $i");
      }

      // Check final profile checklist
      final checklistUpdatedStart = DateTime.now();
      final checklistupdated = await UserData().getProfileChecklist();
      print(
          "Final checklist fetch time: ${DateTime.now().difference(checklistUpdatedStart).inSeconds} seconds");

      expect(checklistupdated['profile_completion_percentage'], 100);
      expect(checklistupdated['booking_item_exists'], true);
      expect(checklistupdated['portfolio_exists'], true);
      expect(checklistupdated['profile_completed'], true);
    },
    timeout: Timeout(Duration(minutes: 2)), // Increased timeout
  );
}
