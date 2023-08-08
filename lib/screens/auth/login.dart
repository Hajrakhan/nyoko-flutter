import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/login.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/forget_pass.dart';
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
  bool remember = false;
  bool loading = false;
  bool isemailerr = false;
  bool ispasserr = false;
  bool iserr = false;
  bool showPass = false;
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
    if (passwordController.text.isEmpty) {
      setState(() {
        ispasserr = true;
      });
      return false;
    }

    return true;
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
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
                  ispasserr
                      ? inputCustom(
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
                          errorText: 'Please enter your password',
                          validator: (value) {
                            if (value!.isEmpty) {
                              passwordController.text =
                                  'Please enter your password';
                            }
                            return null;
                          },
                        )
                      : inputCustom(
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
                          validator: (value) {
                            if (value!.isEmpty) {
                              passwordController.text =
                                  'Please enter your password';
                            }
                            return null;
                          },
                        ),
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    children: [
                      checkboxCustom(
                        text: 'Remember me ',
                        value: remember,
                        onChanged: (value) {
                          setState(() {
                            remember = value!;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  loading
                      ? Center(
                          child: buttonCustom(
                            title: 'Please wait...',
                            onPressed: () {},
                          ),
                        )
                      : buttonCustom(
                          title: 'Sign In',
                          onPressed: () {
                            //validate the form
                            bool valid = validate();
                            if (!valid) {
                              loading = false;
                              return;
                            }
                            //close the keyboard
                            FocusScope.of(context).unfocus();
                            EasyLoading.show(status: 'Signing in...');
                            LoginModel loginModel = LoginModel(
                              email: emailController.text,
                              password: passwordController.text,
                            );

                            Provider.of<Authentication>(context, listen: false)
                                .login(loginModel)
                                .then((value) => {
                                      if (value == 200)
                                        {
                                          EasyLoading.dismiss(),
                                          RestartWidget.restartApp(context),
                                        },
                                      if (value == 401)
                                        {
                                          EasyLoading.showError(
                                              'Invalid email or password'),
                                          emailController.clear(),
                                          passwordController.clear(),
                                          setState(() {
                                            loading = false;
                                            iserr = true;
                                            error = 'Invalid email or password';
                                          }),
                                        },
                                      if (value == 500)
                                        {
                                          EasyLoading.showError('Server error'),
                                          emailController.clear(),
                                          passwordController.clear(),
                                          setState(() {
                                            loading = false;
                                            iserr = true;
                                            error = 'Server error';
                                          }),
                                        },
                                    });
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
                                screen: const SignUpScreen(), withNavBar: true);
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
    );
  }
}
