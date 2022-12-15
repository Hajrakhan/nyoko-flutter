import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/profile.dart';

class Profile {
  static final LocalStorage storage = LocalStorage('nyoko');
  static ProfileModel? profile;
  static Future<ProfileModel> getProfile() async {
    final response =
        await ApiWrapper.get('/user/profile/', isauthenticated: true);
    if (response.statusCode == 200) {
      profile = ProfileModel.fromJson(response.body);
      return profile!;
    }
    return profile!;
  }

  //switch the profile
  static Future<void> switchProfile(String id) async {
    await ApiWrapper.post('/user/switch/role/', isauthenticated: true);
  }
}
