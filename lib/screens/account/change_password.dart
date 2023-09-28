import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/account/widgets/inputfeild.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class ChangePassword extends StatefulWidget {
  static const routeName = '/change_password';
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  int currentIndex = 0;
  bool showPassword = false;
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: kBackgroundColor,
        elevation: 0,
        title: TopBar(
          title: 'NYOKO',
          logedIn: false,
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              headingCommon('Change Password'),
              const SizedBox(height: 20),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                decoration: BoxDecoration(
                  color: kCommonContainerColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    inputFeildSettings(
                      hintText: 'Old Password',
                      controller: _oldPasswordController,
                      inputType: TextInputType.visiblePassword,
                      obscureText: !showPassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          showPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: kSecondaryColor,
                        ),
                        onPressed: () {
                          setState(() {
                            showPassword = !showPassword;
                          });
                        },
                      ),
                      maxLines: 1,
                      validator: (value) {
                        if (value.isEmpty) {
                          return 'Please enter your email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    inputFeildSettings(
                      hintText: 'New Password',
                      controller: _newPasswordController,
                      inputType: TextInputType.visiblePassword,
                      obscureText: true,
                      maxLines: 1,
                      validator: (value) {
                        if (value.isEmpty) {
                          return 'Please enter your email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    inputFeildSettings(
                      hintText: 'Repeat Password',
                      controller: _confirmPasswordController,
                      inputType: TextInputType.visiblePassword,
                      obscureText: true,
                      maxLines: 1,
                      validator: (value) {
                        if (value.isEmpty) {
                          return 'Please enter your email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        cancelBtnCommon(
                            text: 'Cancel',
                            onPressed: () {
                              Navigator.of(context).pop();
                            }),
                        isLoading
                            ? submitBtnCommon(
                                text: 'Submitting..', onPressed: (() => {}))
                            : submitBtnCommon(
                                text: 'Submit',
                                onPressed: () {
                                  if (_newPasswordController.text !=
                                      _confirmPasswordController.text) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(const SnackBar(
                                      content: Text(
                                          'New password and confirm password does not match'),
                                    ));
                                    return;
                                  }
                                  if (_newPasswordController.text.length < 6) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(const SnackBar(
                                      content: Text(
                                          'Password must be at least 6 characters'),
                                    ));
                                    return;
                                  }

                                  UpdatePasswordModel updatePasswordModel =
                                      UpdatePasswordModel(
                                          currentPassword:
                                              _oldPasswordController.text,
                                          newPassword:
                                              _newPasswordController.text,
                                          reNewPassword:
                                              _confirmPasswordController.text);
                                  EasyLoading.show(
                                      status: 'Changing Password...');
                                  Provider.of<ProfileP>(context, listen: false)
                                      .setPassword(updatePasswordModel)
                                      .then((value) {
                                    if (value == 204) {
                                      EasyLoading.dismiss();
                                      EasyLoading.showSuccess(
                                          'Password changed successfully');
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                        backgroundColor: Colors.green,
                                        content: Text(
                                            'Password changed successfully',
                                            style:
                                                TextStyle(color: Colors.white)),
                                      ));
                                      Navigator.of(context).pop();
                                    } else {
                                      EasyLoading.dismiss();
                                      EasyLoading.showError(
                                          'Something went wrong, please try again');
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                        content: Text(
                                            'Something went wrong, please try again'),
                                      ));
                                    }
                                  });
                                }),
                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
