import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/models/forgotpass.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/auth/reset_pass.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/auth/widgets/error.dart';
import 'package:nyoko/screens/auth/widgets/heading.dart';
import 'package:nyoko/screens/auth/widgets/input_feild.dart';
import 'package:nyoko/screens/auth/widgets/text.dart';
import 'package:provider/provider.dart';

import '../../widgets/infowidget.dart';

class ForgotPassScreen extends StatefulWidget {
  static const routeName = 'forgotpass';
  ForgotPassScreen({
    super.key,
  });

  @override
  State<ForgotPassScreen> createState() => _ForgotPassScreenState();
}

class _ForgotPassScreenState extends State<ForgotPassScreen> {
  TextEditingController emailController = TextEditingController();
  bool remember = false;
  bool iserr = false;
  String error = '';

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  GestureDetector(
                    onTap: () {
                      GoRouter.of(context).pop();
                    },
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(
                    height: 50,
                  ),
                  headingCustom(
                    title: 'Forgot Password',
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  textCustom(
                    maxLines: 2,
                    title:
                        'Enter your email address below, and we will send you a code to reset your password.',
                  ),
                  iserr ? const SizedBox(height: 10) : const SizedBox(),
                  iserr == true
                      ? Container(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InfoWidget(
                            content: error!,
                            type: iserr == true ? 'error' : 'success',
                          ),
                        )
                      : const SizedBox.shrink(),
                  const SizedBox(
                    height: 40,
                  ),
                  inputCustom(
                      hint: 'Email address',
                      controller: emailController,
                      obscureText: false,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.validateEmail),
                  const SizedBox(
                    height: 40,
                  ),
                  buttonCustom(
                    title: 'Send',
                    onPressed: () {
                      if (emailController.text.isEmpty) {
                        setState(() {
                          iserr = true;
                          error = 'Please fill all the fields';
                        });
                        return false;
                      }
                      if (!emailController.text.contains('@')) {
                        setState(() {
                          iserr = true;
                          error = 'Please enter the right email address';
                        });
                        return false;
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
                                iserr = false,
                                EasyLoading.dismiss(),

                                //status codde changed from 204 to 200
                                if (value == 200)
                                  {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => MessageScreen(
                                                  args: ScreenArguments(
                                                    message2: null,
                                                    title:
                                                        'Password reset link sent',
                                                    message:
                                                        "Please check your email for a password reset link. If you don’t see it in your inbox within a few minutes, please check your spam folder.",
                                                    button: null,
                                                  ),
                                                )))
                                  }
                                else
                                  {
                                    setState(() {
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
