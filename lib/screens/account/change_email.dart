import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/account/widgets/inputfeild.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';

class ChangeEmail extends StatefulWidget {
  const ChangeEmail({super.key});

  @override
  State<ChangeEmail> createState() => _ChangeEmailState();
}

class _ChangeEmailState extends State<ChangeEmail> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _newEmailController = TextEditingController();
  final TextEditingController _repatEmailController = TextEditingController();
  int currentIndex = 0;
  bool showPassword = false;
  String? error;
  bool? isError;

  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    bool isLoading = false;
    return Scaffold(
      appBar: AppBar(),
      body: GestureDetector(
        onTap: () {
          // FocusScope.of(context).unfocus();
        },
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(
                left: AlignmentConstants.horizontalPadding,
                right: AlignmentConstants.horizontalPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const Text(
                  'Add new email address',
                  style: TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w600),
                ),
                Column(
                  children: [
                    // ignore: prefer_const_constructors
                    SizedBox(
                      height: 30,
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
                        hintText: 'Current Password',
                        controller: _emailController,
                        inputType: TextInputType.visiblePassword,
                        obscureText: !showPassword,
                        maxLines: 1,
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
                        validator: Validators.passwordValidation),
                    const SizedBox(height: 20),
                    inputFeildSettings(
                        hintText: 'New Email',
                        controller: _newEmailController,
                        inputType: TextInputType.emailAddress,
                        obscureText: false,
                        validator: Validators.validateEmail),
                    const SizedBox(height: 20),
                    inputFeildSettings(
                        hintText: 'Repeat Email',
                        controller: _repatEmailController,
                        inputType: TextInputType.emailAddress,
                        obscureText: false,
                        validator: Validators.validateEmail),
                    const SizedBox(height: 20),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        cancelBtnCommon(
                            text: 'Cancel',
                            onPressed: (() => {
                                  Navigator.of(context).pop(),
                                })),
                        submitBtnCommon(
                            text: 'Submit',
                            onPressed: () {
                              error = null;

                              if (_emailController.text.isNotEmpty &&
                                  _newEmailController.text.isNotEmpty &&
                                  _repatEmailController.text.isNotEmpty) {
                                if (_newEmailController.text ==
                                    _repatEmailController.text) {
                                  _repatEmailController.text =
                                      _repatEmailController.text!.trim();
                                  print(_emailController.text);
                                  if (!RegExp(
                                          r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$')
                                      .hasMatch(_newEmailController.text)) {
                                    setState(() {
                                      error =
                                          'Please add a valid email address';
                                      isError = true;
                                    });
                                  } else {
                                    UpdateEmailModel updateEmailModel =
                                        UpdateEmailModel(
                                            newEmail: _newEmailController.text,
                                            currentPassword:
                                                _emailController.text);
                                    FocusScope.of(context).unfocus();

                                    EasyLoading.show(status: 'Changing email');

                                    Provider.of<ProfileP>(context,
                                            listen: false)
                                        .setEmail(updateEmailModel)
                                        .then((value) {
                                      FocusScope.of(context).unfocus();

                                      if (value == 204) {
                                        EasyLoading.dismiss();
                                        setState(() {
                                          isError = false;
                                          error = 'Email updated successfully';
                                        });
                                      } else {
                                        EasyLoading.dismiss();
                                        setState(() {
                                          error = 'Error updating email';
                                          isError = true;
                                        });
                                      }
                                    });
                                  }
                                } else {
                                  isLoading = false;

                                  setState(() {
                                    error =
                                        'Please add same email in both fields';
                                    isError = true;
                                  });
                                }
                              } else {
                                isLoading = false;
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
      ),
    );
  }
}
