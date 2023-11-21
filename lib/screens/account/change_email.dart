import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/account/widgets/inputfeild.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:provider/provider.dart';

class ChangeEmail extends StatefulWidget {
  static const routeName = 'change_email';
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
  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    bool isLoading = false;
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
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
                    height: 40,
                  ),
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
                            if (_emailController.text.isNotEmpty &&
                                _newEmailController.text.isNotEmpty &&
                                _repatEmailController.text.isNotEmpty) {
                              if (_newEmailController.text ==
                                  _repatEmailController.text) {
                                UpdateEmailModel updateEmailModel =
                                    UpdateEmailModel(
                                        newEmail: _newEmailController.text,
                                        currentPassword: _emailController.text);
                                EasyLoading.show(status: 'Changing email');
                                Provider.of<ProfileP>(context, listen: false)
                                    .setEmail(updateEmailModel)
                                    .then((value) {
                                  if (value == 204) {
                                    EasyLoading.dismiss();
                                    showGeneralDialog(
                                        context: context,
                                        pageBuilder: (context, animation,
                                            secondaryAnimation) {
                                          return AlertDialog(
                                            backgroundColor:
                                                ColorConsts.kCardsColor,
                                            elevation: 20,
                                            title: const Text('Sucess'),
                                            content: const Text(
                                                'Email updated successfully.'),
                                            actions: [
                                              TextButton(
                                                  onPressed: () {
                                                    Navigator.of(context).pop();
                                                  },
                                                  child: const Text('Ok'))
                                            ],
                                          );
                                        });
                                  } else {
                                    EasyLoading.dismiss();
                                    showGeneralDialog(
                                        context: context,
                                        pageBuilder: (context, animation,
                                            secondaryAnimation) {
                                          return AlertDialog(
                                            backgroundColor:
                                                ColorConsts.kCardsColor,
                                            elevation: 20,
                                            title: const Text('Error'),
                                            content: const Text(
                                                'Error changing email.'),
                                            actions: [
                                              TextButton(
                                                  onPressed: () {
                                                    Navigator.of(context).pop();
                                                  },
                                                  child: const Text('Ok'))
                                            ],
                                          );
                                        });
                                  }
                                });
                              } else {
                                isLoading = false;
                                showGeneralDialog(
                                    context: context,
                                    pageBuilder: (context, animation,
                                        secondaryAnimation) {
                                      return AlertDialog(
                                        backgroundColor:
                                            ColorConsts.kCardsColor,
                                        elevation: 20,
                                        title: const Text('Error'),
                                        content: const Text(
                                            'Please enter same email in both fields'),
                                        actions: [
                                          TextButton(
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                              },
                                              child: const Text('Ok'))
                                        ],
                                      );
                                    });
                              }
                            } else {
                              isLoading = false;
                              showGeneralDialog(
                                  context: context,
                                  pageBuilder:
                                      (context, animation, secondaryAnimation) {
                                    return AlertDialog(
                                      title: const Text('Error'),
                                      content: const Text(
                                          'Please fill all the fields'),
                                      actions: [
                                        TextButton(
                                            onPressed: () {
                                              Navigator.of(context).pop();
                                            },
                                            child: const Text('Ok'))
                                      ],
                                    );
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
