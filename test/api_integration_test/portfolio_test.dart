import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/backend/locations.dart';
import 'package:nyoko/backend/portfolio.dart';
import 'package:nyoko/models/chat.dart';
import 'package:nyoko/models/invite.dart';
import 'package:nyoko/models/location.dart';
import 'package:nyoko/models/portfolio.dart';
import 'package:nyoko/models/searched.dart';
import 'package:nyoko/screens/common/contact_us.dart';
import 'package:web_socket_channel/io.dart';

void main() {
  List<PortfolioModel>? portfolioList;
  setUp(() async {
    await dotenv.load(fileName: '.env');
    const email = 'hajra@nyoko.com';
    const password = 'Qwerty@123';
    final responseLogin = await Auth.login(email, password);

    expect(responseLogin, 200);
  });
  group('Portfolio APIs', () {
    test('addPortfolio() should return a status code 201', () async {
      final result = await Portfolio.addPortfolio(
          "/Users/apple/Documents/FlutterDev/projects/nyoko-flutter-main/nyoko-flutter/assets/sample.jpeg");

      // Ensure the result is a StreamedResponse
      expect(result.statusCode, 201);
    });
    test('getPortfolio() should return a List of PortfolioModel', () async {
      portfolioList = await Portfolio.getPortfolio();

      // Ensure the results are a list of PortfolioModel
      expect(portfolioList!, isA<List<PortfolioModel>>());
    });

    test('deletePortfolio() should return a status code 200', () async {
      final result = await Portfolio.deletePortfolio(portfolioList!.first.id);

      // Ensure the result is a status code
      expect(result, 200);
    });
  });
}
