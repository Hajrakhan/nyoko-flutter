import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/checklist.dart';
import 'package:nyoko/models/transection.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:nyoko/providers/chatp.dart';

class ProfileP with ChangeNotifier {
  bool? isLoading;
  // int? completionStatus;
  ChecklistModel? checklist;

  //is verified photographer

  //current profile type

  Future<void> getChecklist() async {
    isLoading = true;
    var response = await UserData().getProfileChecklist();
    checklist = ChecklistModel.fromMap(response);
    isLoading = false;
    notifyListeners();
  }

  //is me
  bool isMe(int? id, {String? username}) {
    LocalStorage storage = LocalStorage('nyoko');
    if (id != null) {
      if (storage.getItem('id') == id) {
        return true;
      }
    }
    if (username != null) {
      if (storage.getItem('username') == username) {
        return true;
      }
    }
    return false;
  }

//check for data verified

  //upload profile image
}
