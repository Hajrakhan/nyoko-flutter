import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/forgotpass.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/auth/widgets/error.dart';
import 'package:nyoko/screens/auth/widgets/heading.dart';
import 'package:nyoko/screens/auth/widgets/input_feild.dart';
import 'package:nyoko/screens/auth/widgets/text.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class ResetPassScreen extends StatefulWidget {
  static const routeName = 'resetpass/:code';
  String code;
  ResetPassScreen({super.key, required this.code});

  @override
  State<ResetPassScreen> createState() => _ResetPassScreenState();
}

class _ResetPassScreenState extends State<ResetPassScreen> {
  //form key
  final _formKey = GlobalKey<FormState>();
  TextEditingController codeController = TextEditingController();
  TextEditingController passController = TextEditingController();
  TextEditingController npassController = TextEditingController();
  bool remember = false;
  bool loading = false;
  bool isemailerr = false;
  bool ispasserr = false;
  bool iserr = false;
  String error = '';

  @override
  void initState() {
    // TODO: implement initState
    codeController.text = widget.code;

    super.initState();
  }

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print(widget.code);
    EasyLoading.dismiss();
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
              child: Form(
                key: _formKey,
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
                      ],
                    ),
                    const SizedBox(
                      height: 50,
                    ),
                    headingCustom(
                      title: 'Reset Password',
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    textCustom(
                      maxLines: 2,
                      title:
                          'Enter The Code Sent To Your Email To Reset Your Password.',
                    ),
                    iserr ? const SizedBox(height: 10) : const SizedBox(),
                    iserr
                        ? errorCustom(title: error, context: context)
                        : const SizedBox(),
                    const SizedBox(
                      height: 20,
                    ),
                    inputCustom(
                      hint: 'Code',
                      controller: codeController,
                      obscureText: false,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value!.isEmpty) {}
                        return null;
                      },
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    inputCustom(
                      hint: 'New Password',
                      controller: passController,
                      obscureText: true,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value!.isEmpty) {
                          codeController.text = 'Please enter code from email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    inputCustom(
                      hint: 'Confirm Password',
                      controller: npassController,
                      obscureText: true,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value!.isEmpty) {
                          codeController.text = 'Please enter code from email';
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
                            title: 'Reset Password',
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                if (passController.text !=
                                    npassController.text) {
                                  setState(() {
                                    iserr = true;
                                    error = 'Passwords do not match';
                                  });
                                } else {
                                  setState(() {
                                    loading = true;
                                  });
                                  EasyLoading.show(status: 'In progress...');
                                  //close the keyboard
                                  FocusScope.of(context).unfocus();
                                  ResetPassModel forgotPassModel =
                                      ResetPassModel(
                                    uid: '',
                                    token: codeController.text,
                                    password: passController.text,
                                    confirmPassword: npassController.text,
                                  );
                                  UserData()
                                      .resetPassword(codeController.text,
                                          passController.text)
                                      .then((value) => {
                                            if (value == 200)
                                              {
                                                setState(() {
                                                  loading = false;
                                                }),
                                                RestartWidget.restartApp(
                                                    context),
                                              }
                                            else
                                              {
                                                setState(() {
                                                  loading = false;
                                                  iserr = true;
                                                  error = value.toString() +
                                                      ' : ' +
                                                      '${value == 400 ? 'Invalid code' : 'Something went wrong'}';
                                                }),
                                              }
                                          });
                                }
                              }
                              EasyLoading.show(status: 'In progress...');
                              EasyLoading.dismiss();
                              //close the keyboard
                              FocusScope.of(context).unfocus();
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
