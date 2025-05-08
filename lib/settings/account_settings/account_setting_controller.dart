import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/parse_error.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/loading_message.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/settings/account_settings/blocked_model.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

class AccountController extends GetxController {
  RxInt isSelected = 0.obs;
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

  bool isPhotographer(context) => AuthController().isVerifiedPhotographer;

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

  onChangeEmail(context, isWeb) async {
    try {
      error.value = "";
      if (!isWeb) FocusScope.of(context).unfocus();

      if (passwordController.text.isNotEmpty &&
          newEmailController.text.isNotEmpty &&
          repatEmailController.text.isNotEmpty) {
        if (newEmailController.text == repatEmailController.text) {
          repatEmailController.text = repatEmailController.text.trim();
          if (!RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$')
              .hasMatch(newEmailController.text)) {
            throw Exception(ValidationErrors.invalidEmail);
          } else {
            UpdateEmailModel updateEmailModel = UpdateEmailModel(
                newEmail: newEmailController.text,
                currentPassword: passwordController.text);
            EasyLoading.show(status: LoadingMessage.updatingEmail);
            String value = await Profile.setEmail(updateEmailModel);
            if (value == "success") {
              isError.value = false;
              error.value = SuccessMessage.emailUpdatedSuccessfully;
              await Future.delayed(const Duration(seconds: 3));
              error.value = "";
            }
          }
        } else {
          throw Exception(ValidationErrors.emailDoNotMatch);
        }
      } else {
        throw Exception(ValidationErrors.pleaseFillAllFields);
      }
    } catch (e) {
      String errorMessage = parseError(e);
      error.value = errorMessage;
      isError.value = true;
    } finally {
      EasyLoading.dismiss();
    }
  }

  onChangePassword(context, isWeb) async {
    if (!isWeb) FocusScope.of(context).unfocus();
    try {
      error.value = "";
      if (newPasswordController.text.isNotEmpty &&
          confirmPasswordController.text.isNotEmpty) {
        if (newPasswordController.text != confirmPasswordController.text) {
          throw Exception(ValidationErrors.passwordsDoNotMatch);
        } else if (newPasswordController.text.length < 8) {
          throw Exception(ValidationErrors.passwordmustbe8Chars);
        } else {
          UpdatePasswordModel updatePasswordModel = UpdatePasswordModel(
              currentPassword: passwordController.text,
              newPassword: newPasswordController.text,
              reNewPassword: confirmPasswordController.text);

          EasyLoading.show(status: LoadingMessage.changingPassword);
          String value = await Profile.setPassword(updatePasswordModel);
          EasyLoading.dismiss();

          if (value == "success") {
            isError.value = false;
            error.value = SuccessMessage.passwordUpdated;
            await Future.delayed(const Duration(seconds: 3));
            error.value = "";
          }
        }
      } else {
        throw Exception(ValidationErrors.pleaseFillAllFields);
      }
    } catch (e) {
      EasyLoading.dismiss();
      String errorMessage = parseError(e);
      error.value = errorMessage;
      isError.value = true;
    } finally {
      EasyLoading.dismiss();
    }
  }

  onChangeUsername(context) {
    // usernameController.text = usernameController.text.trim();
    // RegExp usernameRegex = RegExp(r'^[a-zA-Z0-9_\,.]{8,20}$');
    // //validate the form
    // if (usernameController.text.isEmpty) {
    //   isError.value = true;
    //   error.value = ValidationErrors.emptyUsername;
    // } else if (passwordController.text.isEmpty) {
    //   isError.value = true;
    //   error.value = ValidationErrors.emptyPassword;
    // } else if (!usernameRegex.hasMatch(usernameController.text)) {
    //   error.value = ValidationErrors.invalidUsername;
    //   isError.value = true;
    // } else {
    //   FocusScope.of(context).unfocus();

    //   EasyLoading.show(status: LoadingMessage.loading);
    //   LocalStorage storage;
    //   Profile.updateUsername(
    //     usernameController.text,
    //     passwordController.text,
    //   ).then((value) async {
    //     EasyLoading.dismiss();
    //     if (value['status'] == 200) {
    //       storage = LocalStorage('nyoko');
    //       storage.setItem('username', usernameController.text);
    //       isError.value = false;
    //       error.value = SuccessMessage.usernameUpdated;
    //       await Future.delayed(const Duration(seconds: 3));
    //       error.value = "";
    //     } else {
    //       isError.value = true;
    //       var decodedJson = json.decode(value["message"].toString());

    //       if (decodedJson.containsKey('username')) {
    //         print(decodedJson);
    //         error.value = decodedJson["username"][0];

    //         isError.value = true;
    //       } else {
    //         error.value = decodedJson["error"];
    //         isError.value = true;
    //       }
    //     }
    //   });
    // }
  }

  onCancel(context, isWeb) {
    if (!isWeb) {
      emptyAllFields();
      FocusScope.of(context).unfocus();

      Navigator.of(context).pop();
    } else {
      Get.find<SettingController>().isSelected.value = 0;
      if (AuthController().isVerifiedPhotographer == true) {
        GoRouter.of(context).go('/${AppRoutes.dashbaordScreen}');
      } else {
        GoRouter.of(context).go('/${AppRoutes.homeScreen}');
      }
    }
  }

  emptyAllFields() {
    passwordController.text = "";
    newEmailController.text = "";
    repatEmailController.text = "";
    confirmPasswordController.text = "";
    newPasswordController.text = "";
  }

  restartController() {
    emptyAllFields();
    usernameController.text = "";
    error.value = "";
    isError.value = false;
    showPassword = false.obs;
    showPassword1 = false.obs;
    showPassword2 = false.obs;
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
    EasyLoading.show(status: "Loading");
    await UserData().unblockUser(userId).then((value) async {
      if (value == 200) {
        blockedUsers.removeAt(index);
        blockedUsers.refresh();
        EasyLoading.dismiss();
        error.value = "The user has been unblocked";
        isError.value = false;
        await Future.delayed(const Duration(seconds: 3));
        error.value = "";
      } else {
        EasyLoading.dismiss();

        error.value = SystemErrorMessages.failedToUnblockUser;
      }
    });
  }
}
