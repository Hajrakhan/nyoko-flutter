import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/loading_message.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/settings/account_settings/blocked_model.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/search/controller/home_controller.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:provider/provider.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';

class AccountController extends GetxController {
  RxBool showPassword = false.obs;
  RxBool showPassword1 = false.obs;
  RxBool showPassword2 = false.obs;

  RxString error = "".obs;
  RxBool isError = false.obs;
  final TextEditingController passwordController = TextEditingController();
  //email Fields
  final TextEditingController newEmailController = TextEditingController();
  final TextEditingController repatEmailController = TextEditingController();

  //Change password fields
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  //Change username
  final TextEditingController usernameController = TextEditingController();

  //blocked user
  RxBool isLoading = false.obs;
  RxList<BlockedModel> blockedUsers = <BlockedModel>[].obs;

  bool isPhotographer(context) => ProfileController().isVerifiedPhotographer;

  onIconClick() {
    isError.value = false;
    error.value = "";
    showPassword.value = !showPassword.value;
  }

  onIconClickNewPassword() {
    isError.value = false;
    error.value = "";
    showPassword1.value = !showPassword1.value;
  }

  onIconClickRepeatPassword() {
    isError.value = false;
    error.value = "";
    showPassword2.value = !showPassword2.value;
  }

  onChangeEmail(context) {
    error.value = "";
    FocusScope.of(context).unfocus();

    if (passwordController.text.isNotEmpty &&
        newEmailController.text.isNotEmpty &&
        repatEmailController.text.isNotEmpty) {
      if (newEmailController.text == repatEmailController.text) {
        repatEmailController.text = repatEmailController.text!.trim();
        if (!RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$')
            .hasMatch(newEmailController.text)) {
          error.value = MessageText.invalidEmail;
          isError.value = true;
        } else {
          UpdateEmailModel updateEmailModel = UpdateEmailModel(
              newEmail: newEmailController.text,
              currentPassword: passwordController.text);
          EasyLoading.show(status: LoadingMessage.updatingEmail);
          Profile.setEmail(updateEmailModel).then((value) {
            EasyLoading.dismiss();
            if (value == 204) {
              isError.value = false;
              error.value = MessageText.emailUpdatedSuccessfully;
              emptyAllFields();
            } else {
              error.value = MessageText.emailNotUpdated;
              isError.value = true;
            }
          });
        }
      } else {
        error.value = MessageText.emailDoNotMatch;
        isError.value = true;
      }
    } else {
      error.value = MessageText.pleaseFillAllFields;
      isError.value = true;
    }
  }

  onChangePassword(context) {
    FocusScope.of(context).unfocus();

    error.value = "";
    if (newPasswordController.text.isNotEmpty &&
        confirmPasswordController.text.isNotEmpty) {
      if (newPasswordController.text != confirmPasswordController.text) {
        error.value = 'Passwords do not match';
        isError.value = true;
      } else if (newPasswordController.text.length < 8) {
        error.value = 'Password must be at least 8 characters';
        isError.value = true;
      } else {
        UpdatePasswordModel updatePasswordModel = UpdatePasswordModel(
            currentPassword: passwordController.text,
            newPassword: newPasswordController.text,
            reNewPassword: confirmPasswordController.text);

        EasyLoading.show(status: 'Changing Password...');
        Profile.setPassword(updatePasswordModel).then((value) {
          EasyLoading.dismiss();

          if (value == "success") {
            emptyAllFields();
            isError.value = false;

            error.value = 'Password updated successfully';
          } else {
            error.value = value;
            isError.value = true;
          }
        });
      }
    } else {
      error.value = 'Please fill all the fields';
      isError.value = true;
    }
  }

  onChangeUsername(context) {
    usernameController.text = usernameController.text.trim();
    RegExp usernameRegex = RegExp(r'^[a-zA-Z0-9_\,.]{8,20}$');
    //validate the form
    if (usernameController.text.isEmpty) {
      isError.value = true;
      error.value = 'Please add your username';
    } else if (passwordController.text.isEmpty) {
      isError.value = true;
      error.value = 'Please add your password';
    } else if (!usernameRegex.hasMatch(usernameController.text)) {
      error.value = 'Please enter a valid username';
      isError.value = true;
    } else {
      FocusScope.of(context).unfocus();

      EasyLoading.show(status: 'Loading...');
      LocalStorage storage;
      Profile.updateUsername(
        usernameController.text,
        passwordController.text,
      ).then((value) => {
            EasyLoading.dismiss(),
            if (value['status'] == 200)
              {
                storage = LocalStorage('nyoko'),
                storage.setItem('username', usernameController.text),
                isError.value = false,
                error.value = 'Username updated successfully'
              }
            else
              {
                isError.value = true,
                error.value = json.decode(value['message'].toString())['error']
              },
          });
    }
  }

  onCancel(context) {
    emptyAllFields();
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop();
  }

  emptyAllFields() {
    passwordController.text = "";
    newEmailController.text = "";
    repatEmailController.text = "";
    confirmPasswordController.text = "";
    newPasswordController.text = "";
  }

  @override
  void onInit() {
    getBlockedUsers();
    super.onInit();
  }

  Future getBlockedUsers() async {
    isLoading.value = true;
    UserData().getBlockedUsers().then((value) {
      blockedUsers.value = value;
      isLoading.value = false;
    });
  }

  unBlockAccount(int userId, index, context) async {
    await UserData().unblockUser(userId).then((value) {
      if (value == 200) {
        showSnackBar("The user has been unblocked.", true, context);
        HomeController homeController = Get.find();
        homeController.pagingController1.value.refresh();

        blockedUsers.removeAt(index);
        print(blockedUsers.length);
        blockedUsers.refresh();
      } else {
        showSnackBar(
            "Failed to unblock user. Try again later!", false, context);
      }
    });
  }

  showSnackBar(text, bool success, context) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          text,
          style: const TextStyle(
            fontFamily: 'lato',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color.fromARGB(255, 238, 238, 238),
          ),
        ),
        backgroundColor: success == true
            ? ColorConsts.kAcceptButtonColor
            : const Color.fromARGB(255, 255, 69, 58),
        dismissDirection: DismissDirection.up,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).size.height - 70,
            left: 10,
            right: 10),
      ));
}
