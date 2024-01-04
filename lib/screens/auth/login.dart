import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/models/login.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/screens/auth/forget_pass.dart';
import 'package:nyoko/screens/auth/invitation.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/auth/widgets/input_feild.dart';
import 'package:nyoko/screens/auth/widgets/link.dart';
import 'package:nyoko/screens/auth/widgets/text.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

import '../../Utils/validators.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = 'login';
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  //form key
  final _formKey = GlobalKey<FormState>();
  bool showPass = false;
  String error = '';

  bool errorVisible = false;
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print('Navigation Stack: ${Navigator.of(context).widget.pages}');

    // ignore: deprecated_member_use
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Center(
          child: Container(
            width: MediaQuery.of(context).size.width,
            //background image

            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'NYOKO',
                      style: TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.w700,
                        color: ColorConsts.kHeadingsAndLogosColor,
                      ),
                    ),
                    const SizedBox(
                      height: 50,
                    ),
                    errorVisible
                        ? const InfoWidget(
                            content: 'Invalid email or password',
                            type: 'error',
                          )
                        : const SizedBox.shrink(),
                    const SizedBox(
                      height: 20,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        textCustom(title: 'Recieved an invite? '),
                        linkCustom(
                            title: 'Sign up here',
                            onTap: () {
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: const SignupInvitationCodeScreen(),
                                  withNavBar: true);
                            },
                            underlined: true),
                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    inputCustom(
                        hint: 'Email address',
                        controller: emailController,
                        obscureText: false,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.validateEmail),
                    const SizedBox(
                      height: 20,
                    ),
                    inputCustom(
                        hint: 'Password',
                        controller: passwordController,
                        obscureText: showPass ? false : true,
                        trailingIcon: GestureDetector(
                          onTap: () {
                            setState(() {
                              showPass = !showPass;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Icon(
                              showPass
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.grey,
                              size: 20,
                            ),
                          ),
                        ),
                        keyboardType: TextInputType.visiblePassword,
                        validator: Validators.passwordValidation),
                    const SizedBox(
                      height: 43,
                    ),
                    buttonCustom(
                      title: 'Sign In',
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          //close the keyboard
                          FocusScope.of(context).unfocus();
                          EasyLoading.show(status: 'Signing in...');
                          LoginModel loginModel = LoginModel(
                            email: emailController.text,
                            password: passwordController.text,
                          );

                          Provider.of<Authentication>(context, listen: false)
                              .login(loginModel)
                              .then((value) {
                            if (value == 200) {
                              EasyLoading.dismiss();
                              GoRouter.of(context).pushReplacement('/');
                            }
                            if (value == 401) {
                              EasyLoading.dismiss();
                              setState(() {
                                errorVisible = true;
                              });
                            }
                            if (value == 500) {
                              EasyLoading.showError('Server error');
                            }
                          });
                        }
                      },
                    ),
                    const SizedBox(
                      height: 48,
                    ),
                    linkCustom(
                      title: 'Forgot Password?',
                      underlined: true,
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(
                          context,
                          screen: ForgotPassScreen(),
                          withNavBar: true,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
