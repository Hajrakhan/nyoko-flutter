import 'dart:convert';
import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/topten.dart';
import 'package:nyoko/models/transection.dart';

class TransactionsBe {
  static Future<TopTenModel> getTopTen() async {
    try {
      final response = await ApiWrapper.get('/payment/topten/');
      var data = json.decode(utf8.decode(response.bodyBytes));
      return TopTenModel.fromMap(data as Map<String, dynamic>);
    } catch (e, s) {
      print(s);
      throw Exception(e);
    }
  }

  // /payment
  static Future<List<Transaction>> payments() async {
    try {
      final response = await ApiWrapper.get('/payment/', isauthenticated: true);
      final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));

      List<Transaction> transactions = data
          .map((e) => Transaction.fromMap(e as Map<String, dynamic>))
          .toList();
      transactions.sort((a, b) => b.id!.compareTo(a.id!));
      return transactions;
    } catch (e, s) {
      print(s);
      throw Exception(e);
    }
  }
}
