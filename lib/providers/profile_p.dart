import 'package:flutter/foundation.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/models/profile.dart';

class ProfileP with ChangeNotifier {
  Future<ProfileModel> getProfile() async {
    ProfileModel profile = await Profile.getProfile();
    return profile;
  }

  //is verified photographer
  bool isVerifiedPhotographer() {
    LocalStorage storage = LocalStorage('nyoko');
    if (storage.getItem('data_verified') != null) {
      print(storage.getItem('data_verified'));
      return true;
    }
    return false;
  }
}
