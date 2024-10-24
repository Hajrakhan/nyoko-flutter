import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/settings/account_settings/screens/blocked_users_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_currency.dart';
import 'package:nyoko/settings/account_settings/screens/change_email_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_password_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_username_screen.dart';
import 'package:nyoko/settings/account_settings/screens/delete_account.dart';
import 'package:nyoko/settings/account_settings/screens/revenue.dart';
import 'package:nyoko/settings/account_settings/widgets/account-setting-list.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/setting-controller.dart';

class AccountScreenWeb extends StatefulWidget {
  AccountScreenWeb({super.key, index});

  @override
  State<AccountScreenWeb> createState() => _AccountScreenWebState();
}

class _AccountScreenWebState extends State<AccountScreenWeb> {
  int? index;

  SettingController settingController = Get.find();

  AccountController accountController = Get.put(AccountController());

  @override
  void initState() {
    // TODO: implement initState
    accountController.isSelected.value =
        ProfileController().isVerifiedPhotographer
            ? index != null
                ? index!
                : 0
            : index != null
                ? index!
                : 1;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: MyAppBar(),
        body: SingleChildScrollView(
          child: Container(
            padding: EdgeInsets.only(
              top: 30,
              left: AlignmentConstants.getHorizontalPaddingWeb(context),
              right: AlignmentConstants.getHorizontalPaddingWeb(context),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AccountSettinWidgets().settingsList(context),
                Container(
                  width: MediaQuery.of(context).size.width * 0.13,
                ),
                Container(
                  padding: const EdgeInsets.only(top: 30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(() {
                        if (accountController.isSelected.value == 0) {
                          return Container(
                              width: MediaQuery.of(context).size.width * 0.5,
                              child: revenueScreenWidget(context, true));
                        }
                        if (accountController.isSelected.value == 1) {
                          return SizedBox(
                              width: AlignmentConstants.formWidth,
                              child: changeEmailWidget(context, true));
                        }
                        if (accountController.isSelected.value == 2) {
                          return Container(
                              width: AlignmentConstants.formWidth,
                              child: changePassword(context, true));
                        }
                        if (accountController.isSelected.value == 3) {
                          return Container(
                              width: AlignmentConstants.formWidth,
                              child: changeUsernameWidget(context, true));
                        }
                        if (accountController.isSelected.value == 4) {
                          return Container(
                              width: AlignmentConstants.formWidth,
                              child: changeCurrencyWidget(context, true));
                        }
                        if (accountController.isSelected.value == 5) {
                          return Container(
                              width: AlignmentConstants.formWidth,
                              child: blockedUsersWidget(context, true));
                        }
                        if (accountController.isSelected.value == 6) {
                          return Container(
                              width: MediaQuery.of(context).size.width * 0.5,
                              child: DeleteAccountWidget(isWeb: true));
                        }
                        return SizedBox();
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
