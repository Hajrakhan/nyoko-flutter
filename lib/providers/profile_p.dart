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

  //switch the profile
  Future<void> switchProfile() async {
    await Profile.switchProfile();
  }

  //update the profile
  Future<int> updateProfile(ProfileModel profile) async {
    int status = await Profile.updateProfile(profile);
    notifyListeners();
    return status;
  }
}
