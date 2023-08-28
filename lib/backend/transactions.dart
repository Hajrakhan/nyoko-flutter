import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/topten.dart';

class TransactionsBe {
  static Future<TopTenModel> getTopTen() async {
    final response = await ApiWrapper.get('/payment/topten/');
    var data = response.body;
    return TopTenModel.fromMap(data as Map<String, dynamic>);
  }
}
