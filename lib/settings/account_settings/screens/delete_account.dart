import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/messages/messaging-controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/splash/splash_screen.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';

String deactivateText =
    "Your data will be retained for 30 days after account deactivation. After this period, it will be permanently deleted if you don't log in to your account.";
String deleteText =
    "When you delete your Nyoko account, you won't be able to retrieve it in the future. Your profile will be permanently deleted.";

class DeleteAccount extends StatefulWidget {
  DeleteAccount({
    Key? key,
  }) : super(key: key);
  @override
  State<DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends State<DeleteAccount> {
  BottombarController bottombarController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(leading: backButton(context)),
        body: Container(
          width: AlignmentConstants.formWidth,
          child: SingleChildScrollView(
              padding: const EdgeInsets.only(
                  left: AlignmentConstants.horizontalPadding,
                  right: AlignmentConstants.horizontalPadding),
              child: DeleteAccountWidget(
                isWeb: false,
              )),
        ));
  }
}

class DeleteAccountWidget extends StatefulWidget {
  bool isWeb;
  DeleteAccountWidget({Key? key, required this.isWeb}) : super(key: key);

  @override
  State<DeleteAccountWidget> createState() => _DeleteAccountWidgetState();
}

class _DeleteAccountWidgetState extends State<DeleteAccountWidget> {
  AuthController authController = Get.find();
  bool? isError1;
  final TextEditingController _passController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  String? error = "";
  int _selectedValue = 0;

  bool? isError;

  String? error1 = "";

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Form(
      key: _formKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 20),
        const Text(
          "We're Sorry to See You Go",
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              color: ColorConsts.kHeadingsAndLogosColor,
              fontSize: 22,
              fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 20),
        const Text(
          "If you want to take a break from Nyoko, you can temporarily deactivate this account. If you want to permanently delete your account, let us know.",
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            overflow: TextOverflow.ellipsis,
            fontSize: 14,
            color: ColorConsts.kBodyTextColor,
            fontFamily: kFontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        error != ""
            ? InfoWidget(
                content: error,
                type: isError == true ? AppString.error : AppString.success,
              )
            : const SizedBox.shrink(),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(
              vertical: AlignmentConstants.spaceBetweenCards),
          padding: EdgeInsets.all(widget.isWeb ? 20 : 10),
          decoration: BoxDecoration(
            color: ColorConsts.kCardsColor,
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
          ),
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedValue = 1;
              });
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Deactivate account', style: AppStyles.bodyBold()),
                    Text(
                      'Deactivating account is temporary.',
                      style: AppStyles.h10LightBold(),
                    ),
                    SizedBox(
                      width: widget.isWeb ? width * 0.25 : width * 0.7,
                      child: Text(deactivateText,
                          maxLines: 8,
                          overflow: TextOverflow.ellipsis,
                          style:
                              AppStyles.h10(color: ColorConsts.kBodyTextColor)),
                    ),
                  ],
                ),
                Theme(
                    data: ThemeData(
                      //here change to your color
                      unselectedWidgetColor: Colors.white,
                    ),
                    child: Radio(
                      activeColor: ColorConsts.kTextColor,
                      value: 1,
                      groupValue: _selectedValue,
                      onChanged: (value) {
                        setState(() {
                          _selectedValue = value!;
                        });
                      },
                    )),
              ],
            ),
          ),
        ),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(
              vertical: AlignmentConstants.spaceBetweenCards),
          padding: EdgeInsets.all(widget.isWeb ? 20 : 10),
          decoration: BoxDecoration(
            color: ColorConsts.kCardsColor,
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
          ),
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedValue = 2;
              });
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Delete account', style: AppStyles.bodyBold()),
                    Text(
                      'Deleting account is permanent.',
                      style: AppStyles.h10LightBold(),
                    ),
                    Container(
                      width: widget.isWeb ? width * 0.25 : width * 0.7,
                      child: Text(deleteText,
                          maxLines: 8,
                          overflow: TextOverflow.ellipsis,
                          style:
                              AppStyles.h10(color: ColorConsts.kBodyTextColor)),
                    ),
                  ],
                ),
                Theme(
                    data: ThemeData(
                      //here change to your color
                      unselectedWidgetColor: Colors.white,
                    ),
                    child: Radio(
                      activeColor: ColorConsts.kTextColor,
                      value: 2,
                      groupValue: _selectedValue,
                      onChanged: (value) {
                        setState(() {
                          _selectedValue = value!;
                        });
                      },
                    )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: SettingButtons.cancelBtnCommon(
                isWeb: widget.isWeb,
                text: 'Cancel',
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ),
            SizedBox(
              width: widget.isWeb ? 30 : 20,
            ),
            Expanded(
                child: SettingButtons.submitBtnCommon(
              isWeb: widget.isWeb,
              text: "Continue",
              onPressed: () {
                if (_selectedValue == 0) {
                  setState(() {
                    error = 'Please select one option';
                    isError = true;
                  });
                } else {
                  setState(() {
                    isError = false;
                    error = "";
                  });
                  if (widget.isWeb) {
                    return showDialog<void>(
                        context: context,
                        builder: (context) => AlertDialog(
                            backgroundColor: ColorConsts.popupColor,
                            content:
                                StatefulBuilder(builder: (context, setState) {
                              return SizedBox(
                                width: width * 0.35,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        WebReusedWidgets().backButton(context),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: 1,
                                      itemBuilder: (context, index) {
                                        return onOptionSelect(widget.isWeb);
                                      },
                                    ),
                                  ],
                                ),
                              );
                            })));
                  } else {
                    return showModalBottomSheet(
                        isScrollControlled: true,
                        context: context,
                        constraints: BoxConstraints(),
                        backgroundColor: ColorConsts.kCardsColor,
                        shape: const RoundedRectangleBorder(
                          // <-- SEE HERE
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        builder: (context) {
                          return onOptionSelect(widget.isWeb);
                        }).then((value) => setState(() {}));
                  }
                }
              },
            ))
          ],
        ),
      ]),
    );
  }

  Widget onOptionSelect(isWeb) {
    bool showPassword = false;
    _passController.text = "";
    error1 = "";
    error = "";
    return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
      return Container(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20),
        decoration: BoxDecoration(
          color: isWeb ? Colors.transparent : ColorConsts.kCardsColor,
          borderRadius: const BorderRadius.all(
            Radius.circular(20),
          ),
        ),
        width: MediaQuery.of(context).size.width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (!isWeb)
              Center(
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.only(top: 7),
                  width: 40,
                  child: const Divider(thickness: 5, color: ColorConsts.other),
                ),
              ),
            Container(
                padding:
                    EdgeInsets.only(top: widget.isWeb ? 0 : 15, bottom: 15),
                child: Text(
                  _selectedValue == 1
                      ? 'Are you sure you want to deactivate this account?'
                      : 'Are you sure you want to delete this account?',
                  style: AppStyles.bodyBold(),
                )),
            Text(
                '${_selectedValue == 1 ? deactivateText : deleteText} Please enter your password below to perform this action.',
                style: widget.isWeb
                    ? WebStyles.h9(ColorConsts.kBodyTextColor,
                        letterspacing: 0.5)
                    : AppStyles.h10()),
            const SizedBox(
              height: 20,
            ),
            error1 != ""
                ? Container(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InfoWidget(
                      content: error1!,
                      type: isError1 == true
                          ? AppString.error
                          : AppString.success,
                    ),
                  )
                : const SizedBox.shrink(),
            Padding(
              padding: EdgeInsets.only(top: widget.isWeb ? 0 : 20),
              child: inputField(
                  isWeb: widget.isWeb,
                  title: 'Current Password',
                  controller: _passController,
                  inputType: TextInputType.visiblePassword,
                  obscureText: !showPassword,
                  maxLines: 1,
                  trailingIcon: IconButton(
                    icon: Icon(
                      showPassword ? Icons.visibility : Icons.visibility_off,
                      color: ColorConsts.kHeadingsAndLogosColor,
                    ),
                    onPressed: () {
                      setState(() {
                        showPassword = !showPassword;
                      });
                    },
                  ),
                  validator: Validators.passwordValidation),
            ),
            const SizedBox(
              height: 20,
            ),
            Row(
              children: [
                Expanded(
                  child: SettingButtons.cancelBtnCommon(
                      text: "Cancel",
                      onPressed: () {
                        Navigator.of(context).pop();
                      }),
                ),
                SizedBox(
                  width: widget.isWeb ? 30 : 20,
                ),
                Expanded(
                  child: SettingButtons.submitBtnCommon(
                    text: "Submit",
                    onPressed: () async {
                      if (_passController.text == "") {
                        setState(() {
                          error1 = 'Enter your password';
                          isError1 = true;
                        });
                      } else {
                        String text =
                            _selectedValue == 1 ? 'disable' : 'delete';

                        await UserData()
                            .deleteUser(_passController.text, text)
                            .then((value) {
                          if (value == 200) {
                            Navigator.of(context).pop();
                            Navigator.of(context).pop();
                            AuthController().logout().then((value) => {
                                  if (ProfileController()
                                          .isVerifiedPhotographer ==
                                      true)
                                    {
                                      Profile.switchToUser(),
                                    },
                                  Get.delete<LoginController>(),
                                  Navigator.of(context)
                                      .popUntil((route) => route.isFirst),
                                  if (isWeb)
                                    {
                                      Notifications.disconnect(),
                                      Get.delete<LoginController>(),
                                      Get.delete<PhotoshootController>(),
                                      Get.delete<NotificationController>(),
                                      Get.delete<BottombarController>(),
                                      Get.delete<ProfileController>(),
                                      Get.delete<ChatControllerGetx>(),
                                      Get.delete<HomeController>(),
                                      Get.delete<SettingController>(),
                                      Get.delete<MessagingController>(),
                                      GoRouter.of(context).pushReplacement(
                                          '/${AppRoutes.loginScreen}')
                                    }
                                  else
                                    {
                                      PersistentNavBarNavigator.pushNewScreen(
                                        context,
                                        withNavBar: false,
                                        screen: SplashScreen(),
                                      ),
                                    }
                                });
                          } else if (value == 403) {
                            if (isWeb) {
                              Navigator.of(context).pop();

                              showSnackBar(
                                  "This action cannot be performed as you have an active booking. Please go to bookings for more details",
                                  false,
                                  context);
                            } else {
                              setState(() {
                                error =
                                    "This action cannot be performed as you have an active booking. Please go to bookings for more details";
                                isError = true;
                              });
                              Navigator.of(context).pop();
                            }
                          } else if (value == 400) {
                            // Navigator.of(context).pop();
                            setState(() {
                              error1 = "Incorrect password please try again";
                              isError1 = true;
                            });
                          }
                        });
                      }
                    },
                  ),
                )
              ],
            ),
            const SizedBox(
              height: 30,
            )
          ],
        ),
      );
    });
  }
}
