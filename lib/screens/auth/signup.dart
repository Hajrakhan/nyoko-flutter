import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/Utils/validators.dart';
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
import 'package:nyoko/screens/common/aboutus.screen.dart';
import 'package:nyoko/screens/common/privacypolicy.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class SignUpScreen extends StatefulWidget {
  static const routeName = 'signup';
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
  String? error;
  bool? isError;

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
    TextStyle defaultStyle = TextStyle(
      color: ColorConsts.kTextColor,
      fontSize: 12.0,
    );
    TextStyle linkStyle = TextStyle(color: Colors.blue);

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
                      textCustom(title: 'Already a member? ', fontSize: 12),
                      linkCustom(
                          title: 'Sign in',
                          fontSize: 12,
                          underlined: true,
                          onTap: () {
                            GoRouter.of(context)
                                .replace('/${LoginScreen.routeName}');
                          }),
                    ],
                  ),
                  error != null
                      ? Container(
                          padding: const EdgeInsets.only(bottom: 10, top: 20),
                          child: InfoWidget(
                            content: error!,
                            type: isError == true ? 'error' : 'success',
                          ),
                        )
                      : const SizedBox.shrink(),
                  const SizedBox(
                    height: 40,
                  ),
                  inputCustom(
                      hint: 'Full Name',
                      controller: nameController,
                      obscureText: false,
                      keyboardType: TextInputType.name,
                      validator: Validators.fullNameValidation),
                  const SizedBox(
                    height: 20,
                  ),
                  inputCustom(
                      hint: 'Email',
                      controller: emailController,
                      obscureText: false,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.validateEmail),

                  const SizedBox(
                    height: 20,
                  ),
                  //note: Only letters(a-z), numbers(0-9), underscore(_), and periods(,) are allowed. Also, username cannot be less than 8 and greater than 20 characters.

                  inputCustom(
                      hint: 'Username',
                      controller: usernameController,
                      obscureText: false,
                      keyboardType: TextInputType.name,
                      validator: Validators.usernameValidation),

                  const SizedBox(
                    height: 20,
                  ),
                  const Text(
                    'Only letters(a-z), numbers(0-9), underscore(_), and periods(,) are allowed. Username cannot be less than 8 and greater than 20 characters.',
                    style: TextStyle(
                      color: ColorConsts.kBodyTextColor,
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
                      validator: Validators.passwordValidation),
                  const SizedBox(
                    height: 20,
                  ),

                  //note: Only letters(a-z), numbers(0-9), underscore(_), and periods(,) are allowed. Also, username cannot be less than 8 and greater than 20 characters.
                  const Text(
                    "Note: Password should consist of at least 8 characters, including at least one lower case, one upper case, one numeric digit one special character.",
                    style: TextStyle(
                      color: ColorConsts.kBodyTextColor,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(
                    height: 40,
                  ),
                  RichText(
                    text: TextSpan(
                      style: defaultStyle,
                      children: <TextSpan>[
                        const TextSpan(
                            text: 'By clicking Sign Up, you agree to our '),
                        TextSpan(
                            text: 'Terms and Conditions',
                            style: linkStyle,
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                GoRouter.of(context)
                                    .push('/${TermsAndConditions.routename}');
                              }),
                        const TextSpan(text: ' and that you have read our '),
                        TextSpan(
                            text: 'Privacy Policy',
                            style: linkStyle,
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                GoRouter.of(context)
                                    .push('/${PrivacyPolicy.routename}');
                              }),
                        const TextSpan(
                            text:
                                'You may receive email notification from us and opt out at anytime')
                      ],
                    ),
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
                          setState(() {
                            isError = true;
                            error = 'Please accept the privacy policy';
                          });

                          return;
                        }
                        EasyLoading.show(status: 'Creating account...');
                        emailAvailability().then((value) {
                          EasyLoading.dismiss();
                          if (value == 406) {
                            Navigator.of(context).push(MaterialPageRoute(
                                builder: (BuildContext context) {
                              return OtpVerificationScreen(
                                  email: emailController.text.toString(),
                                  password: null);
                            }));
                          } else if (value != 200) {
                            setState(() {
                              isError = true;
                              error = 'Email already exists';
                            });
                            return;
                          } else {
                            usernameAvailability().then((value) {
                              if (value != 200) {
                                setState(() {
                                  isError = true;
                                  error = 'Username already exists';
                                });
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
                                          if (value.statusCode == 201)
                                            {
                                              setState(() {
                                                isError = false;
                                                error =
                                                    'Account created successfully';
                                                isError = null;
                                              }),
                                              Navigator.of(context).push(
                                                  MaterialPageRoute(builder:
                                                      (BuildContext context) {
                                                return OtpVerificationScreen(
                                                    email: signupModel.email
                                                        .toString(),
                                                    password: signupModel
                                                        .password
                                                        .toString());
                                              }))
                                            },
                                          if (value.statusCode == 400)
                                            {
                                              //make it line this is {"key": "error "} shows like Key: error

                                              json
                                                  .decode(value.body)
                                                  .forEach((key, value) => {
                                                        setState(() {
                                                          isError = true;
                                                          error =
                                                              '$key: $value';
                                                        })
                                                      }),

                                              EasyLoading.dismiss(),
                                            },
                                          if (value.statusCode == 500)
                                            {
                                              setState(() {
                                                isError = true;
                                                error = 'Something went wrong';
                                              }),
                                              EasyLoading.dismiss(),
                                            },
                                          EasyLoading.dismiss(),
                                        });
                              }
                            });
                          }
                        });
                      }),
                  SizedBox(height: 20)
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
