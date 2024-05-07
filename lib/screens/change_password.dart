import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/account/widgets/inputfeild.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';

class ChangePassword extends StatefulWidget {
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
  String? error;
  bool? isError;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: backButton(context)),
      body: Padding(
        padding: const EdgeInsets.only(
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Add new password',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              ),
              Column(
                children: [
                  const SizedBox(
                    height: 40,
                  ),
                  error != null
                      ? Container(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InfoWidget(
                            content: error!,
                            type: isError == true
                                ? AppString.error
                                : AppString.success,
                          ),
                        )
                      : const SizedBox.shrink(),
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
                          color: ColorConsts.kHeadingsAndLogosColor,
                        ),
                        onPressed: () {
                          setState(() {
                            showPassword = !showPassword;
                          });
                        },
                      ),
                      maxLines: 1,
                      validator: Validators.validateEmail),
                  const SizedBox(height: 20),
                  inputFeildSettings(
                      hintText: 'New Password',
                      controller: _newPasswordController,
                      inputType: TextInputType.visiblePassword,
                      obscureText: true,
                      maxLines: 1,
                      validator: Validators.validateEmail),
                  const SizedBox(height: 20),
                  inputFeildSettings(
                      hintText: 'Repeat Password',
                      controller: _confirmPasswordController,
                      inputType: TextInputType.visiblePassword,
                      obscureText: true,
                      maxLines: 1,
                      validator: Validators.validateEmail),
                  const SizedBox(height: 10),
                  const SizedBox(height: 20),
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
                                error = null;
                                if (_newPasswordController.text.isNotEmpty &&
                                    _confirmPasswordController
                                        .text.isNotEmpty) {
                                  if (_newPasswordController.text !=
                                      _confirmPasswordController.text) {
                                    setState(() {
                                      error = 'Passwords do not match';
                                      isError = true;
                                    });
                                  } else if (_newPasswordController
                                          .text.length <
                                      8) {
                                    setState(() {
                                      error =
                                          'Password must be at least 8 characters';
                                      isError = true;
                                    });
                                  } else {
                                    UpdatePasswordModel updatePasswordModel =
                                        UpdatePasswordModel(
                                            currentPassword:
                                                _oldPasswordController.text,
                                            newPassword:
                                                _newPasswordController.text,
                                            reNewPassword:
                                                _confirmPasswordController
                                                    .text);
                                    FocusScope.of(context).unfocus();

                                    EasyLoading.show(
                                        status: 'Changing Password...');
                                    Provider.of<ProfileP>(context,
                                            listen: false)
                                        .setPassword(updatePasswordModel)
                                        .then((value) {
                                      if (value == 204) {
                                        EasyLoading.dismiss();
                                        setState(() {
                                          isError = false;

                                          error =
                                              'Password updated successfully';
                                        });
                                      } else {
                                        EasyLoading.dismiss();
                                        setState(() {
                                          error =
                                              'Something went wrong, please try again';
                                          isError = true;
                                        });
                                      }
                                    });
                                  }
                                } else {
                                  setState(() {
                                    error = 'Please fill all the fields';
                                    isError = true;
                                  });
                                }
                              }),
                    ],
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
