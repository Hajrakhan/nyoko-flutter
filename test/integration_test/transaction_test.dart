import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/transactions.dart';
import 'package:nyoko/models/topten.dart';
import 'package:nyoko/models/transection.dart';

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group("Transactions", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
    });

    test("Get Top Ten", () async {
      final topTen = await TransactionsBe.getTopTen();
      expect(topTen, isA<TopTenModel>(), reason: "Valid Top Ten");
    });

    test("Get Payments", () async {
      final transaction = await TransactionsBe.payments();
      expect(transaction, isA<TransactionModel>(), reason: "Valid Transaction");
    });
  });
}
