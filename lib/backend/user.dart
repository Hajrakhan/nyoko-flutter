import 'package:nyoko/Utils/api.dart';

class UserData {
  //get user data by id
  Future<dynamic> getUserData(int id) async {
    var response = await ApiWrapper.get('/user/$id/');
    return response.body;
  }
}
