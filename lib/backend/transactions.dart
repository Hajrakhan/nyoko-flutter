import 'dart:convert';

import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/topten.dart';
import 'package:nyoko/models/transection.dart';

class TransactionsBe {
  static Future<TopTenModel> getTopTen() async {
    try {
      final response =
          await ApiWrapper.get('/payment/topten/', isauthenticated: true);
      var data = json.decode(utf8.decode(response.bodyBytes));
      return TopTenModel.fromMap(data as Map<String, dynamic>);
    } catch (e) {
      throw Exception(e);
    }
  }

  // /payment
  static Future<List<Transaction>> payments() async {
    try {
      final response = await ApiWrapper.get('/payment/', isauthenticated: true);
      final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));

      List<Transaction> transactions = data
          .map((e) => Transaction.fromJson(e as Map<String, dynamic>))
          .toList();

      return transactions;
    } catch (e) {
      throw Exception(e);
    }
  }
}
