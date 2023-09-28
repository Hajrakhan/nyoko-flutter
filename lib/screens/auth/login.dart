import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/login.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/forget_pass.dart';
import 'package:nyoko/screens/auth/invitation.dart';
import 'package:nyoko/screens/auth/signup.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/auth/widgets/checkbox.dart';
import 'package:nyoko/screens/auth/widgets/error.dart';
import 'package:nyoko/screens/auth/widgets/heading.dart';
import 'package:nyoko/screens/auth/widgets/input_feild.dart';
import 'package:nyoko/screens/auth/widgets/link.dart';
import 'package:nyoko/screens/auth/widgets/text.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/login';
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

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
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
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      height: 150,
                    ),
                    Text(
                      'NYOKO',
                      style: TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.w800,
                        color: kSecondaryColor,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    inputCustom(
                      hint: 'Email address',
                      controller: emailController,
                      obscureText: false,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter your email address';
                        }
                        if (!value.contains('@')) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),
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
                            showPass ? Icons.visibility : Icons.visibility_off,
                            color: Colors.grey,
                            size: 20,
                          ),
                        ),
                      ),
                      keyboardType: TextInputType.visiblePassword,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    buttonCustom(
                      title: 'Sign In',
                      onPressed: () {
                        EasyLoading.show(status: 'Signing in...');

                        // if (_formKey.currentState!.validate()) {
                        //   //close the keyboard
                        //   FocusScope.of(context).unfocus();
                        //   EasyLoading.show(status: 'Signing in...');
                        //   LoginModel loginModel = LoginModel(
                        //     email: emailController.text,
                        //     password: passwordController.text,
                        //   );

                        //   Provider.of<Authentication>(context, listen: false)
                        //       .login(loginModel)
                        //       .then((value) => {
                        //             if (value == 200)
                        //               {
                        //                 EasyLoading.dismiss(),
                        //                 RestartWidget.restartApp(context),
                        //               },
                        //             if (value == 401)‹
                        //               {
                        //                 EasyLoading.showError(
                        //                     'Invalid email or password'),
                        //               },
                        //             if (value == 500)
                        //               {
                        //                 EasyLoading.showError('Server error'),
                        //               },
                        //           });
                        // }
                      },
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        textCustom(title: 'New member? '),
                        linkCustom(
                            title: 'Sign Up',
                            onTap: () {
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: const SignupInvitationCodeScreen(),
                                  withNavBar: true);
                            }),
                      ],
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    linkCustom(
                      title: 'Forgot Password?',
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: const ForgotPassScreen(), withNavBar: true);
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
