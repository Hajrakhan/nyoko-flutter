import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/models/forgotpass.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/auth/reset_pass.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/auth/widgets/error.dart';
import 'package:nyoko/screens/auth/widgets/heading.dart';
import 'package:nyoko/screens/auth/widgets/input_feild.dart';
import 'package:nyoko/screens/auth/widgets/text.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class ForgotPassScreen extends StatefulWidget {
  static const routeName = '/forgotpass';
  const ForgotPassScreen({super.key});

  @override
  State<ForgotPassScreen> createState() => _ForgotPassScreenState();
}

class _ForgotPassScreenState extends State<ForgotPassScreen> {
  TextEditingController emailController = TextEditingController();
  bool remember = false;
  bool loading = false;
  bool isemailerr = false;
  bool ispasserr = false;
  bool iserr = false;
  String error = '';
  bool validate() {
    if (emailController.text.isEmpty) {
      setState(() {
        isemailerr = true;
      });
      return false;
    }
    if (!emailController.text.contains('@')) {
      setState(() {
        isemailerr = true;
      });
      return false;
    }

    return true;
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: SingleChildScrollView(
          child: Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            //background image

            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 50,
                  ),
                  Row(
                    children: [
                      //add a back button
                      IconButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(
                          Icons.arrow_back_ios,
                          color: Colors.white,
                        ),
                      ),
                      TopBar(
                        title: 'NYOKO',
                        logedIn: false,
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 50,
                  ),
                  headingCustom(
                    title: 'Forgot Password',
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  textCustom(
                    maxLines: 2,
                    title:
                        'Enter your email address and we will send you a code to reset your password.',
                  ),
                  iserr ? const SizedBox(height: 10) : const SizedBox(),
                  iserr
                      ? errorCustom(title: error, context: context)
                      : const SizedBox(),
                  const SizedBox(
                    height: 20,
                  ),
                  isemailerr
                      ? inputCustom(
                          hint: 'Email address',
                          controller: emailController,
                          obscureText: false,
                          keyboardType: TextInputType.emailAddress,
                          errorText: 'Please enter valid email',
                          validator: (value) {
                            if (value!.isEmpty) {
                              emailController.text = 'Please enter your email';
                            }
                            return null;
                          },
                        )
                      : inputCustom(
                          hint: 'Email address',
                          controller: emailController,
                          obscureText: false,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value!.isEmpty) {
                              emailController.text = 'Please enter your email';
                            }
                            return null;
                          },
                        ),
                  const SizedBox(
                    height: 20,
                  ),
                  loading
                      ? Center(
                          child: Center(
                            child: buttonCustom(
                              title: 'Please wait...',
                              onPressed: () {},
                            ),
                          ),
                        )
                      : buttonCustom(
                          title: 'Send',
                          onPressed: () {
                            bool valid = validate();
                            if (!valid) {
                              return;
                            }
                            EasyLoading.show(status: 'In progress...');
                            //close the keyboard
                            FocusScope.of(context).unfocus();
                            ForgotPassModel forgotPassModel = ForgotPassModel(
                              email: emailController.text,
                            );
                            Provider.of<Authentication>(context, listen: false)
                                .forgotPassword(forgotPassModel)
                                .then((value) => {
                                      if (value == 204)
                                        {
                                          EasyLoading.dismiss(),
                                          setState(() {
                                            loading = false;
                                            Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        MessageScreen(
                                                          args: ScreenArguments(
                                                              title:
                                                                  'Password reset link sent',
                                                              message:
                                                                  'Please check your email for a link to reset your password. If it doesn’t appear within a few minutes, check your spam folder.',
                                                              button:
                                                                  'Change Password',
                                                              route:
                                                                  const ResetPassScreen()),
                                                        )));
                                          }),
                                        }
                                      else
                                        {
                                          EasyLoading.showError(
                                              'Email not found'),
                                          setState(() {
                                            loading = false;
                                            iserr = true;
                                            error = 'Email not found';
                                          }),
                                        }
                                    });
                          },
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
