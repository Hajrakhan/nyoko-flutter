import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/portfolio.dart';
import 'package:nyoko/models/portfolio.dart';

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group("Portfolio", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('adam@gmail.com', 'Pass@Pass2');
    });

    test("Get Portfolio", () async {
      List<PortfolioModel> portfolio = await Portfolio.getPortfolio();
      expect(portfolio, isA<List<PortfolioModel>>(), reason: "Valid Portfolio");
    });

    test("Add Portfolio", () async {
      List<PortfolioModel> portfolio = await Portfolio.getPortfolio();
      if (portfolio.length < 9) {
        await Portfolio.deletePortfolio(portfolio[0].id);
      }
      String path = 'assets/onboard1.png';
      var response = await Portfolio.addPortfolio(path);
      expect(response, isA<StreamedResponse>(), reason: "Valid Response");
    });
  });
}
