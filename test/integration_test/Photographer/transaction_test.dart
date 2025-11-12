import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qpc/backend/auth.dart';
import 'package:qpc/backend/transactions.dart';
import 'package:qpc/models/topten.dart';
import 'package:qpc/models/transection.dart';
import 'dart:io';

Future<Map<String, dynamic>> loadTestData() async {
  final file = File('test/integration_test/test_data.json');
  final jsonString = await file.readAsString();
  final Map<String, dynamic> jsonData = jsonDecode(jsonString);
  return jsonData;
}

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group("Transactions", () {
    setUp(() async {});

    test("Get Top Ten", () async {
      final testData = await loadTestData();
      final testphotoData = testData['testphoto'];

      await Auth.logout();
      await Auth.login(
          testphotoData['email'], testphotoData['password'], 'photographer');
      final topTen = await TransactionsBe.getTopTen();
      expect(topTen, isA<TopTenModel>(), reason: "Valid Top Ten");
    });

    test("Get Payments", () async {
      final testData = await loadTestData();
      final testphotoData = testData['testphoto'];

      await Auth.logout();
      await Auth.login(
          testphotoData['email'], testphotoData['password'], 'photographer');
      final transaction = await TransactionsBe.payments();
      expect(transaction, isA<TransactionModel>(), reason: "Valid Transaction");
    });
  });
}
