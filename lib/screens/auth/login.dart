import 'package:flutter/material.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/models/login.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/auth/widgets/checkbox.dart';
import 'package:nyoko/screens/auth/widgets/error.dart';
import 'package:nyoko/screens/auth/widgets/heading.dart';
import 'package:nyoko/screens/auth/widgets/input_feild.dart';
import 'package:nyoko/screens/auth/widgets/link.dart';
import 'package:nyoko/screens/auth/widgets/text.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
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
        body: Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          //background image
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(
                  'https://images.unsplash.com/photo-1588001832198-c15cff59b078?ixlib=rb-4.0.3&ixid=MnwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8&auto=format&fit=crop&w=687&q=80'),
              fit: BoxFit.cover,
              repeat: ImageRepeat.noRepeat,
              //darken the image
              opacity: 0.7,
              colorFilter: ColorFilter.mode(
                Colors.black54,
                BlendMode.darken,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 50,
                ),
                TopBar(
                  title: 'NYOKO',
                  logedIn: false,
                ),
                const SizedBox(
                  height: 50,
                ),
                headingCustom(
                  title: 'Sign In to Nyoko',
                ),
                const SizedBox(
                  height: 10,
                ),
                Row(
                  children: [
                    textCustom(title: 'New member?'),
                    linkCustom(
                        title: 'Sign Up',
                        onTap: () {
                          Navigator.of(context).pushNamed('/signup');
                        }),
                  ],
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
                        obscureText: true,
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
                        obscureText: true,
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
                          loading = true;
                          bool valid = validate();
                          if (!valid) {
                            loading = false;
                            return;
                          }
                          //close the keyboard
                          FocusScope.of(context).unfocus();
                          LoginModel loginModel = LoginModel(
                            email: emailController.text,
                            password: passwordController.text,
                          );

                          Provider.of<Authentication>(context, listen: false)
                              .login(loginModel)
                              .then((value) => {
                                    if (value == 200)
                                      {
                                        RestartWidget.restartApp(context),
                                      },
                                    if (value == 401)
                                      {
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
                linkCustom(
                  title: 'Forgot Password?',
                  onTap: () {
                    Navigator.of(context).popAndPushNamed('/forgotpass');
                  },
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: isPhotographer
            ? const AuthBottomBar(currentIndex: 4)
            : const BottomBar(
                currentIndex: 4,
              ));
  }
}
