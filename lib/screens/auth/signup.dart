import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/signup.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/auth/otp.dart';
import 'package:nyoko/screens/auth/verfy.dart';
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
  RegExp email = RegExp(kEmailRegEx);
  RegExp password = RegExp(kPasswordRegEx);
  bool showPassword = false;
  bool privacy = false;
  bool loading = false;
  bool iserror = false;
  bool isnameerror = false;
  bool isusernameerror = false;
  bool isemailerror = false;
  bool ispassworderror = false;
  bool isprivacyerror = false;
  bool usernameavailable = true;
  bool emailavailable = true;
  String error = '';
  //validate the form
  bool validate() {
    if (nameController.text.isEmpty) {
      setState(() {
        isnameerror = true;
      });
      return false;
    }
    if (usernameController.text.isEmpty) {
      setState(() {
        isusernameerror = true;
      });
      return false;
    }
    if (usernameController.text.length < 4) {
      setState(() {
        isusernameerror = true;
      });
      return false;
    }
    if (!email.hasMatch(emailController.text)) {
      setState(() {
        isemailerror = true;
      });
      return false;
    }
    if (emailController.text.isEmpty) {
      setState(() {
        isemailerror = true;
      });
      return false;
    }
    if (passwordController.text.isEmpty) {
      setState(() {
        ispassworderror = true;
      });
      return false;
    }
    if (!privacy) {
      setState(() {
        error = 'Please accept the privacy policy';
        isprivacyerror = true;
        iserror = true;
      });
      return false;
    }

    return true;
  }

  //username availability
  Future<void> usernameAvailability() async {
    setState(() {
      loading = true;
    });
    final username = usernameController.text;
    final response = await Provider.of<Authentication>(context, listen: false)
        .checkUsername(username)
        .then((value) => {
              if (value == 200)
                {
                  setState(() {
                    usernameavailable = true;
                  })
                }
              else
                {
                  setState(() {
                    usernameavailable = false;
                  })
                }
            });
  }

  //email availability
  Future<void> emailAvailability() async {
    setState(() {
      loading = true;
    });
    final email = emailController.text;
    final response = await Provider.of<Authentication>(context, listen: false)
        .checkEmail(email)
        .then((value) => {
              if (value == 200)
                {
                  setState(() {
                    emailavailable = true;
                  })
                }
              else
                {
                  setState(() {
                    emailavailable = false;
                  })
                }
            });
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
                iserror ? const SizedBox(height: 10) : const SizedBox(),
                iserror
                    ? errorCustom(title: error, context: context)
                    : const SizedBox(),
                const SizedBox(
                  height: 20,
                ),
                isnameerror
                    ? inputCustom(
                        hint: 'Full Name',
                        controller: nameController,
                        obscureText: false,
                        errorText: 'Please enter your name',
                        keyboardType: TextInputType.name,
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter your name';
                          }
                          return null;
                        },
                      )
                    : inputCustom(
                        hint: 'Full Name',
                        controller: nameController,
                        obscureText: false,
                        keyboardType: TextInputType.name,
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter your name';
                          }
                          return null;
                        },
                      ),
                const SizedBox(
                  height: 20,
                ),
                isemailerror
                    ? inputCustom(
                        hint: 'Email',
                        controller: emailController,
                        obscureText: false,
                        errorText: 'Please enter a valid email',
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter your email';
                          }
                          return null;
                        },
                      )
                    : inputCustom(
                        hint: 'Email',
                        controller: emailController,
                        obscureText: false,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter your email';
                          }
                          return null;
                        },
                      ),

                const SizedBox(
                  height: 20,
                ),
                //note: Only letters(a-z), numbers(0-9), underscore(_), and periods(,) are allowed. Also, username cannot be less than 8 and greater than 20 characters.

                isusernameerror
                    ? inputCustom(
                        hint: 'Username',
                        controller: usernameController,
                        obscureText: false,
                        errorText: 'Please enter valid username',
                        keyboardType: TextInputType.name,
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter your username';
                          }
                          return null;
                        },
                      )
                    : inputCustom(
                        hint: 'Username',
                        controller: usernameController,
                        obscureText: false,
                        keyboardType: TextInputType.name,
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter your username';
                          }
                          return null;
                        },
                      ),
                const SizedBox(
                  height: 20,
                ),
                Text(
                  'Only letters(a-z), numbers(0-9), underscore(_), and periods(,) are allowed. Username cannot be less than 8 and greater than 20 characters.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                ispassworderror
                    ? inputCustom(
                        hint: 'Password',
                        controller: passwordController,
                        obscureText: !showPassword,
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
                        errorText:
                            'use uppercase,lowercase,numbers and special character',
                        keyboardType: TextInputType.visiblePassword,
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter your password';
                          }
                          return null;
                        },
                      )
                    : inputCustom(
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
                Text(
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
                loading
                    ? Center(
                        child: buttonCustom(
                          title: 'Please wait...',
                          onPressed: () {},
                        ),
                      )
                    : buttonCustom(
                        title: 'Sign Up',
                        onPressed: () async {
                          EasyLoading.show(status: 'loading...');
                          loading = true;
                          setState(() {
                            isnameerror = false;
                            isusernameerror = false;
                            isemailerror = false;
                            ispassworderror = false;
                            iserror = false;
                          });
                          var isValid = validate();
                          if (isValid) {
                            usernameAvailability().then((value) {
                              emailAvailability().then((value) {
                                if (!usernameavailable) {
                                  EasyLoading.showError(
                                      'Username already exists');
                                  setState(() {
                                    loading = false;
                                    isusernameerror = true;
                                    error = 'Username already exists';
                                    iserror = true;
                                  });
                                } else if (!emailavailable) {
                                  EasyLoading.showError('Email already exists');
                                  setState(() {
                                    loading = false;
                                    isemailerror = true;
                                    error = 'Email already exists';
                                    iserror = true;
                                  });
                                } else {
                                  SignupModel signupModel = SignupModel(
                                    fullName: nameController.text,
                                    username: usernameController.text,
                                    email: emailController.text,
                                    password: passwordController.text,
                                  );
                                  emailController.clear();
                                  passwordController.clear();
                                  Provider.of<Authentication>(context,
                                          listen: false)
                                      .signUp(signupModel)
                                      .then((value) => {
                                            print(value),
                                            if (value == 201)
                                              {
                                                EasyLoading.dismiss(),
                                                PersistentNavBarNavigator
                                                    .pushNewScreen(context,
                                                        screen: OtpVerificationScreen(
                                                            email: signupModel
                                                                .email
                                                                .toString(),
                                                            password: signupModel
                                                                .password
                                                                .toString()),
                                                        withNavBar: false)
                                              },
                                            if (value != 201)
                                              {
                                                EasyLoading.dismiss(),
                                                setState(() {
                                                  iserror = true;
                                                  error =
                                                      'Something went wrong';
                                                }),
                                                setState(() {
                                                  iserror = true;
                                                  error =
                                                      'Something went wrong';
                                                }),
                                              },
                                          });
                                  loading = false;
                                }
                              });
                            });
                          } else {
                            loading = false;
                          }
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
