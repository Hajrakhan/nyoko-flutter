import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/transactions.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/checklist.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/models/transection.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/notification_p.dart';

class ProfileP with ChangeNotifier {
  bool? isLoading;
  // int? completionStatus;
  ChecklistModel? checklist;
  Future<ProfileModel> getProfile() async {
    ProfileModel profile = await Profile.getProfile();
    return profile;
  }

  //is verified photographer
  bool isVerifiedPhotographer() {
    LocalStorage storage = LocalStorage('nyoko');
    if (storage.getItem('data_verified') != null) {
      if (storage.getItem('data_verified') &&
          storage.getItem('role') == 'photographer') {
        return true;
      }
      return false;
    }
    return false;
  }

  //current profile type
  bool isPhotographer() {
    LocalStorage storage = LocalStorage('nyoko');
    if (storage.getItem('role') == 'photographer') {
      return true;
    }
    return false;
  }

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
  bool get ableToRequest {
    LocalStorage storage = LocalStorage('nyoko');
    if (storage.getItem('data_verified') != null) {
      if (storage.getItem('data_verified')) {
        return false;
      }
      return true;
    }
    return true;
  }

  //upload profile image
  Future<int> uploadProfileImage(String image) async {
    int status = await Profile.updateProfileImage(image);
    notifyListeners();
    return status;
  }

  //upload cover photo
  Future<int> uploadCoverPhoto(String image) async {
    int status = await Profile.updateCoverPhoto(image);
    notifyListeners();
    return status;
  }

  //switch the profile
  Future<void> switchProfile() async {
    var temp = await Profile.switchProfile();

    BookingP bookingP = BookingP();
    bookingP.emptyBookingLists();
    NotificationProvider notif = NotificationProvider();
    notif.emptyNotifications();
    ChatProvider chat = ChatProvider();
    chat.emptyChat();

    await Auth.me();
    return temp;
  }

  //update the profile
  Future<int> updateProfile(ProfileModel profile) async {
    int status = await Profile.updateProfile(profile);
    notifyListeners();
    return status;
  }

  //set email
  Future<int> setEmail(UpdateEmailModel email) async {
    int status = await Profile.setEmail(email);
    notifyListeners();
    return status;
  }

  //set password
  Future<int> setPassword(UpdatePasswordModel password) async {
    int status = await Profile.setPassword(password);
    notifyListeners();
    return status;
  }

  //become a photographer
  Future<int> becomePhotographer(
      String nationalId, String policeClearance, String portfolio) async {
    int status = await Profile.becomePhotographer(
        nationalId, policeClearance, portfolio);
    notifyListeners();
    return status;
  }

  // //completionStatus
  // Future<void> getCompletionStatus() async {
  //   isLoading = true;
  //   await Profile.completionStatus().then((value) {
  //     completionStatus = value;

  //     isLoading = false;
  //   });

  //   notifyListeners();
  // }

  //get currency
  Future<List<CurrencyModel>> getCurrency() async {
    List<CurrencyModel> currency = await Profile.getCurrency();
    return currency;
  }

  //update currency
  Future<int> updateCurrency(String code) async {
    int status = await Profile.updateCurrency(code);
    LocalStorage storage = LocalStorage('nyoko');
    storage.setItem('currency', code);
    return status;
  }

  //update username
  Future updateUsername(String username, String pass) async {
    dynamic status = await Profile.updateUsername(username, pass);
    LocalStorage storage = LocalStorage('nyoko');
    storage.setItem('username', username);
    return status;
  }

  //get all transactions
  Future<TransactionModel> getTransactions() async {
    TransactionModel transactions = await TransactionsBe.payments();
    return transactions;
  }

  //get my id
  int getMyId() {
    LocalStorage storage = LocalStorage('nyoko');
    int id = storage.getItem('id');
    return id;
  }
}
