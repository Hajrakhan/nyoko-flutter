import 'package:nyoko/Utils/api.dart';

class UserData {
  //get user data by id
  Future<dynamic> getUserData(int id) async {
    var response = await ApiWrapper.get('/user/$id/');
    return response.body;
  }

  //get user portfolio by id
  Future<dynamic> getUserPortfolio(int id) async {
    var response = await ApiWrapper.get('/user/portfolio/$id/');
    return response.body;
  }
}
