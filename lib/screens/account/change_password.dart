import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/account/widgets/inputfeild.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class ChangePassword extends StatefulWidget {
  static const routeName = '/change_password';
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  TextEditingController _oldPasswordController = TextEditingController();
  TextEditingController _newPasswordController = TextEditingController();
  TextEditingController _confirmPasswordController = TextEditingController();
  int currentIndex = 0;
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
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
                        hintText: 'New Password',
                        controller: _newPasswordController,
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
                        hintText: 'Repeat Password',
                        controller: _confirmPasswordController,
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
