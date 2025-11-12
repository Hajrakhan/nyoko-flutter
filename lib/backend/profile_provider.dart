import 'package:flutter/material.dart';
import 'package:qpc/backend/user.dart';
import 'package:qpc/models/checklist.dart';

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

//check for data verified

  //upload profile image
}
