import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/splash/splash_screen.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

// Your imports remain the same...

class DeleteAccount extends StatefulWidget {
  const DeleteAccount({Key? key}) : super(key: key);

  @override
  State<DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends State<DeleteAccount> {
  AuthController authController = Get.find();
  final _formKey = GlobalKey<FormState>();
  String? error;
  bool? isError;
  String? error1;
  bool? isError1;
  int _selectedValue = 0;
  String deactivateText =
      "Your data will be retained for 30 days after account deactivation. After this period, it will be permanently deleted if you don't log in to your account.";
  String deleteText =
      "When you delete your Nyoko account, you won't be able to retrieve it in the future. Your profile will be permanently deleted.";
  final TextEditingController _passController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(leading: backButton(context)),
        body: SingleChildScrollView(
            padding: const EdgeInsets.only(
                left: AlignmentConstants.horizontalPadding,
                right: AlignmentConstants.horizontalPadding),
            child: Form(
              key: _formKey,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    const Text(
                      "We're sorry to see you go",
                      style: TextStyle(
                          color: ColorConsts.kHeadingsAndLogosColor,
                          fontSize: 22,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "If you want to take a break from Nyoko, you can temporarily deactivate this account. If you want to permanently delete your account, let us know.",
                      style: TextStyle(
                        fontSize: 14,
                        color: ColorConsts.kBodyTextColor,
                        fontFamily: kFontFamily,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    error != null
                        ? Container(
                            // padding: const EdgeInsets.only(bottom: 10),
                            child: InfoWidget(
                              content: error!,
                              type: isError == true
                                  ? AppString.error
                                  : AppString.success,
                            ),
                          )
                        : const SizedBox.shrink(),
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(
                          vertical: AlignmentConstants.spaceBetweenCards),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: ColorConsts.kCardsColor,
                        borderRadius: BorderRadius.circular(
                            AlignmentConstants.borderRadius),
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
                                Text('Deactivate account',
                                    style: AppStyles.bodyBold()),
                                Text(
                                  'Deactivating account is temporary.',
                                  style: AppStyles.captionLightBold(),
                                ),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.7,
                                  child: Text(deactivateText,
                                      maxLines: 8,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppStyles.caption(
                                          color: ColorConsts.kBodyTextColor)),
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
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: ColorConsts.kCardsColor,
                        borderRadius: BorderRadius.circular(
                            AlignmentConstants.borderRadius),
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
                                Text('Delete account',
                                    style: AppStyles.bodyBold()),
                                Text(
                                  'Deleting account is permanent.',
                                  style: AppStyles.captionLightBold(),
                                ),
                                Container(
                                  width:
                                      MediaQuery.of(context).size.width * 0.7,
                                  child: Text(deleteText,
                                      maxLines: 8,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppStyles.caption(
                                          color: ColorConsts.kBodyTextColor)),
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
                        SettingButtons.cancelBtnCommon(
                          text: 'Cancel',
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                        ElevatedButton(
                          onPressed: () {
                            if (_selectedValue == 0) {
                              setState(() {
                                error = 'Please select one option';
                                isError = true;
                              });
                            } else {
                              setState(() {
                                isError = false;
                                error = null;
                              });
                              bottomSheet();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 15,
                              horizontal: 45,
                            ),
                            backgroundColor: ColorConsts.kPrimaryButtonColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  AlignmentConstants.borderRadius),
                            ),
                          ),
                          child: const Text(
                            "Continue",
                            style: TextStyle(
                                color: ColorConsts.kBackgroundColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w700),
                          ),
                        )
                      ],
                    ),
                  ]),
            )));
  }

  bottomSheet() {
    bool showPassword = false;

    return showModalBottomSheet(
        // enableDrag: true,
        // isDismissible: true,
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
          return StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
            return Container(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 20,
                  right: 20),
              decoration: const BoxDecoration(
                color: ColorConsts.kCardsColor,
                borderRadius: BorderRadius.all(
                  Radius.circular(20),
                ),
              ),
              width: MediaQuery.of(context).size.width,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Center(
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.only(top: 7),
                      width: 40,
                      child:
                          const Divider(thickness: 5, color: ColorConsts.other),
                    ),
                  ),
                  Container(
                      padding: const EdgeInsets.only(top: 15, bottom: 15),
                      child: Text(
                        _selectedValue == 1
                            ? 'Are you sure you want to deactivate this account?'
                            : 'Are you sure you want to delete this account?',
                        style: AppStyles.bodyBold(),
                      )),
                  Text(
                    '${_selectedValue == 1 ? deactivateText : deleteText} Please enter your password below to perform this action.',
                    style: const TextStyle(
                        fontSize: 12,
                        color: ColorConsts.kBodyTextColor,
                        fontFamily: kFontFamily),
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  error1 != null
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
                    padding: EdgeInsets.only(top: 5),
                    child: inputField(
                        title: 'Current Password',
                        controller: _passController,
                        inputType: TextInputType.visiblePassword,
                        obscureText: !showPassword,
                        maxLines: 1,
                        trailingIcon: IconButton(
                          icon: Icon(
                            showPassword
                                ? Icons.visibility
                                : Icons.visibility_off,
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
                    height: 15,
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.9,
                    child: TextButton(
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
                              AuthController().logout().then(
                                    (value) => {
                                      Get.delete<LoginController>(),
                                      Navigator.of(context)
                                          .popUntil((route) => route.isFirst),
                                      PersistentNavBarNavigator.pushNewScreen(
                                        context,
                                        withNavBar: false,
                                        screen: SplashScreen(),
                                      )
                                    },
                                  );

                              // authController.logout().then(
                              //       (value) => {
                              //         GoRouter.of(context).go('/splash'),
                              //       },
                              // );
                            } else if (value == 403) {
                              Navigator.of(context).pop();
                              showSnackBar(
                                  "This action cannot be performed as you have an active booking. Please go to booking for more detail",
                                  false,
                                  context);
                            } else if (value == 400) {
                              Navigator.of(context).pop();
                              showSnackBar("Inorrect Password", false, context);
                            }
                          });
                        }
                      },
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(
                            ColorConsts.kHeadingsAndLogosColor),
                        shape:
                            MaterialStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                        padding: MaterialStateProperty.all(
                          const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 25),
                        ),
                      ),
                      child: const Text(
                        'Submit',
                        style: TextStyle(
                          color: Color.fromARGB(255, 88, 65, 65),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 30,
                  )
                ],
              ),
            );
          });
        });
  }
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
      backgroundColor: success == false
          ? const Color.fromARGB(255, 255, 69, 58).withOpacity(0.22)
          : const Color.fromARGB(255, 52, 199, 89).withOpacity(0.22),
      dismissDirection: DismissDirection.up,
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height - 150,
          left: 10,
          right: 10),
      // margin: EdgeInsets.only(
      // bottom: MediaQuery.of(context).size.height - 70, left: 10, right: 10),
    ));
