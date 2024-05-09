import 'package:get/get.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/user.dart';

class BlockedUserController extends GetxController {
  RxBool isLoading = false.obs;
  RxList<UserModel> blockedUsers = <UserModel>[].obs;

  Future getBlockedUsers() async {
    isLoading.value = true;
    UserData().getBlockedUsers().then((value) {
      blockedUsers.value = value;
      isLoading.value = false;
    });
  }
}
