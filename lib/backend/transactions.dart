import 'package:qap/Utils/functions/api.dart';
import 'package:qap/models/topten.dart';
import 'package:qap/models/transection.dart';

class TransactionsBe {
  static Future<TopTenModel> getTopTen() async {
    try {
      final response =
          await ApiWrapper.get('/payment/topten/', isauthenticated: true);
      return topTenModelFromJson(response.body);
    } catch (e) {
      throw Exception(e);
    }
  }

  // /payment
  static Future<TransactionModel> payments() async {
    try {
      print("getting payments");
      final response = await ApiWrapper.get('/payment/', isauthenticated: true);
      TransactionModel transaction = transactionModelFromJson(response.body);
      return transaction;
    } catch (e) {
      throw Exception(e);
    }
  }
}
