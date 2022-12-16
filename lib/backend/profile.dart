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
  static Future<void> switchProfile() async {
    await ApiWrapper.post('/user/switch/role/', isauthenticated: true);
    if (storage.getItem('role') == 'photographer') {
      storage.setItem('role', 'user');
    } else {
      storage.setItem('role', 'photographer');
    }
  }

  //update the profile
  static Future<int> updateProfile(ProfileModel profile) async {
    final response = await ApiWrapper.put('/user/profile/',
        isauthenticated: true, body: profile.toJson());
    return response.statusCode;
  }
}
