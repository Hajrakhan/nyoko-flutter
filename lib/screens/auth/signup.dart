import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/signup.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/auth/otp.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/auth/widgets/checkbox.dart';
import 'package:nyoko/screens/auth/widgets/heading.dart';
import 'package:nyoko/screens/auth/widgets/input_feild.dart';
import 'package:nyoko/screens/auth/widgets/link.dart';
import 'package:nyoko/screens/auth/widgets/text.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

class SignUpScreen extends StatefulWidget {
  static const routeName = '/signup';
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController usernameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  //form key
  final _formKey = GlobalKey<FormState>();
  RegExp email = RegExp(kEmailRegEx);
  RegExp password = RegExp(kPasswordRegEx);
  bool showPassword = false;
  bool privacy = false;
  bool usernameavailable = true;
  bool emailavailable = true;
  String error = '';
  //username availability
  Future<int> usernameAvailability() async {
    final username = usernameController.text;
    int response = await Provider.of<Authentication>(context, listen: false)
        .checkUsername(username);
    return response;
  }

  //email availability
  Future<int> emailAvailability() async {
    final email = emailController.text;
    final response = await Provider.of<Authentication>(context, listen: false)
        .checkEmail(email);
    return response;
  }

  @override
  void dispose() {
    nameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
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
                    title: 'Sign up to Nyoko',
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    children: [
                      textCustom(title: 'Already a member?'),
                      linkCustom(
                          title: 'Log In',
                          onTap: () {
                            PersistentNavBarNavigator.pushNewScreen(context,
                                screen: const LoginScreen());
                          }),
                    ],
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  inputCustom(
                    hint: 'Full Name',
                    controller: nameController,
                    obscureText: false,
                    keyboardType: TextInputType.name,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Please enter your name';
                      }
                      if (value.split(' ').length < 2) {
                        return 'Please enter your full name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  inputCustom(
                    hint: 'Email',
                    controller: emailController,
                    obscureText: false,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Please enter your email';
                      }
                      // Check if the entered email is valid using a regular expression
                      if (!RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$')
                          .hasMatch(value)) {
                        return 'Please enter a valid email address';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(
                    height: 20,
                  ),
                  //note: Only letters(a-z), numbers(0-9), underscore(_), and periods(,) are allowed. Also, username cannot be less than 8 and greater than 20 characters.

                  inputCustom(
                    hint: 'Username',
                    controller: usernameController,
                    obscureText: false,
                    keyboardType: TextInputType.name,
                    validator: (value) {
                      value = value!.trim();
                      RegExp usernameRegex = RegExp(r'^[a-zA-Z0-9_\,.]{8,20}$');
                      if (!usernameRegex.hasMatch(value)) {
                        return 'Invalid username';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  const Text(
                    'Only letters(a-z), numbers(0-9), underscore(_), and periods(,) are allowed. Username cannot be less than 8 and greater than 20 characters.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  inputCustom(
                    hint: 'Password',
                    controller: passwordController,
                    obscureText: showPassword,
                    trailingIcon: GestureDetector(
                      onTap: () {
                        setState(() {
                          showPassword = !showPassword;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Icon(
                          showPassword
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
                        return 'Please enter your password';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(
                    height: 20,
                  ),

                  //note: Only letters(a-z), numbers(0-9), underscore(_), and periods(,) are allowed. Also, username cannot be less than 8 and greater than 20 characters.
                  const Text(
                    "Note: Password should consist of at least 8 characters, including at least one lower case, one upper case, one numeric digit one special character.",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      checkboxCustom(
                        text: 'Accept ',
                        value: privacy,
                        onChanged: (value) {
                          setState(() {
                            privacy = value!;
                          });
                        },
                      ),
                      linkCustom(
                        title: 'Privacy Policy',
                        onTap: () {},
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  buttonCustom(
                      title: 'Sign Up',
                      onPressed: () async {
                        if (!_formKey.currentState!.validate()) {
                          return;
                        }
                        if (!privacy) {
                          EasyLoading.showError(
                              'Please accept the privacy policy');
                          return;
                        }
                        EasyLoading.show(status: 'Creating account...');
                        usernameAvailability().then((value) {
                          if (value != 200) {
                            EasyLoading.showError('Username already exists');
                            EasyLoading.dismiss();
                            return;
                          }
                          emailAvailability().then((value) {
                            if (value != 200) {
                              EasyLoading.showError('Email already exists');
                              EasyLoading.dismiss();
                              return;
                            } else {
                              SignupModel signupModel = SignupModel(
                                fullName: nameController.text,
                                username: usernameController.text,
                                email: emailController.text,
                                password: passwordController.text,
                              );

                              Provider.of<Authentication>(context,
                                      listen: false)
                                  .signUp(signupModel)
                                  .then((value) => {
                                        print(value),
                                        if (value.statusCode == 201)
                                          {
                                            EasyLoading.showSuccess(
                                                'Account created successfully'),
                                            EasyLoading.dismiss(),
                                            PersistentNavBarNavigator
                                                .pushNewScreen(context,
                                                    screen:
                                                        OtpVerificationScreen(
                                                            email: signupModel
                                                                .email
                                                                .toString(),
                                                            password: signupModel
                                                                .password
                                                                .toString()),
                                                    withNavBar: false)
                                          },
                                        if (value.statusCode == 400)
                                          {
                                            //make it line this is {"key": "error "} shows like Key: error
                                            json
                                                .decode(value.body)
                                                .forEach((key, value) => {
                                                      EasyLoading.showError(
                                                          '$key: $value'),
                                                      EasyLoading.dismiss(),
                                                    }),

                                            EasyLoading.dismiss(),
                                          },
                                        if (value.statusCode == 500)
                                          {
                                            EasyLoading.showError(
                                                'Something went wrong'),
                                            EasyLoading.dismiss(),
                                          },
                                        EasyLoading.dismiss(),
                                      });
                            }
                          });
                        });
                      }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
