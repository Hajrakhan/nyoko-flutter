import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/account/widgets/inputfeild.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class ChangeEmail extends StatefulWidget {
  static const routeName = '/change_email';
  const ChangeEmail({super.key});

  @override
  State<ChangeEmail> createState() => _ChangeEmailState();
}

class _ChangeEmailState extends State<ChangeEmail> {
  TextEditingController _emailController = TextEditingController();
  TextEditingController _newEmailController = TextEditingController();
  TextEditingController _repatEmailController = TextEditingController();
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    bool isLoading = false;
    return Scaffold(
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
                headingCommon('Add new email address'),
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
                        hintText: 'Current Password',
                        controller: _emailController,
                        inputType: TextInputType.visiblePassword,
                        obscureText: true,
                        maxLines: 1,
                        validator: (value) {
                          if (value.isEmpty) {
                            return 'Please enter your password';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      inputFeildSettings(
                        hintText: 'New Email',
                        controller: _newEmailController,
                        inputType: TextInputType.emailAddress,
                        obscureText: false,
                        validator: (value) {
                          if (value.isEmpty) {
                            return 'Please enter your email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      inputFeildSettings(
                        hintText: 'Repeat Email',
                        controller: _repatEmailController,
                        inputType: TextInputType.emailAddress,
                        obscureText: false,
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
                              text: 'Cnacel', onPressed: (() => {})),
                          isLoading
                              ? submitBtnCommon(
                                  text: 'Submitting..', onPressed: (() => {}))
                              : submitBtnCommon(
                                  text: 'Submit',
                                  onPressed: () {
                                    isLoading = true;
                                    if (_emailController.text.isNotEmpty &&
                                        _newEmailController.text.isNotEmpty &&
                                        _repatEmailController.text.isNotEmpty) {
                                      if (_newEmailController.text ==
                                          _repatEmailController.text) {
                                        UpdateEmailModel updateEmailModel =
                                            UpdateEmailModel(
                                                newEmail:
                                                    _newEmailController.text,
                                                currentPassword:
                                                    _emailController.text);
                                        Provider.of<ProfileP>(context,
                                                listen: false)
                                            .setEmail(updateEmailModel)
                                            .then((value) {
                                          if (value == 204) {
                                            isLoading = false;
                                            showGeneralDialog(
                                                context: context,
                                                pageBuilder: (context,
                                                    animation,
                                                    secondaryAnimation) {
                                                  return AlertDialog(
                                                    backgroundColor:
                                                        kAccentColor,
                                                    elevation: 20,
                                                    title:
                                                        const Text('Success'),
                                                    content: const Text(
                                                        'Email updated successfully'),
                                                    actions: [
                                                      TextButton(
                                                          onPressed: () {
                                                            Navigator.of(
                                                                    context)
                                                                .pop();
                                                          },
                                                          child: Text('Ok'))
                                                    ],
                                                  );
                                                });
                                          } else {
                                            isLoading = false;
                                            showGeneralDialog(
                                                context: context,
                                                pageBuilder: (context,
                                                    animation,
                                                    secondaryAnimation) {
                                                  return AlertDialog(
                                                    backgroundColor:
                                                        kAccentColor,
                                                    elevation: 20,
                                                    title: const Text('Error'),
                                                    content: const Text(
                                                        'Please enter correct password'),
                                                    actions: [
                                                      TextButton(
                                                          onPressed: () {
                                                            Navigator.of(
                                                                    context)
                                                                .pop();
                                                          },
                                                          child: Text('Ok'))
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
                                                backgroundColor: kAccentColor,
                                                elevation: 20,
                                                title: Text('Error'),
                                                content: Text(
                                                    'Please enter same email in both fields'),
                                                actions: [
                                                  TextButton(
                                                      onPressed: () {
                                                        Navigator.of(context)
                                                            .pop();
                                                      },
                                                      child: Text('Ok'))
                                                ],
                                              );
                                            });
                                      }
                                    } else {
                                      isLoading = false;
                                      showGeneralDialog(
                                          context: context,
                                          pageBuilder: (context, animation,
                                              secondaryAnimation) {
                                            return AlertDialog(
                                              title: Text('Error'),
                                              content: Text(
                                                  'Please fill all the fields'),
                                              actions: [
                                                TextButton(
                                                    onPressed: () {
                                                      Navigator.of(context)
                                                          .pop();
                                                    },
                                                    child: Text('Ok'))
                                              ],
                                            );
                                          });
                                    }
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
        bottomNavigationBar: isPhotographer
            ? AuthBottomBar(currentIndex: 4)
            : BottomBar(
                currentIndex: 4,
              ));
  }
}
