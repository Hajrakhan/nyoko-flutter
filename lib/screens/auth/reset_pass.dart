import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/forgotpass.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/auth/widgets/error.dart';
import 'package:nyoko/screens/auth/widgets/heading.dart';
import 'package:nyoko/screens/auth/widgets/input_feild.dart';
import 'package:nyoko/screens/auth/widgets/text.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';

class ResetPassScreen extends StatefulWidget {
  static const routeName = 'resetpass/:code';
  String code;
  Function()? onPressed;
  ResetPassScreen({super.key, required this.code, this.onPressed});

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    codeController.text = widget.code;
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
                    onTap: widget.onPressed ??
                        () {
                          context.push('/');
                        },
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(
                    height: 50,
                  ),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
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
                        iserr == true
                            ? Container(
                                padding:
                                    const EdgeInsets.only(bottom: 10, top: 10),
                                child: InfoWidget(
                                  content: error!,
                                  type: iserr == true ? 'error' : 'success',
                                ),
                              )
                            : const SizedBox.shrink(),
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
                            readOnly: true),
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
                              codeController.text =
                                  'Please enter code from email';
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
                              codeController.text =
                                  'Please enter code from email';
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
                                  iserr = false;
                                  if (_formKey.currentState!.validate()) {
                                    if (passController.text.isEmpty ||
                                        npassController.text.isEmpty) {
                                      setState(() {
                                        iserr = true;
                                        error = 'Please fill all the fields';
                                      });
                                    } else if (passController.text !=
                                        npassController.text) {
                                      setState(() {
                                        iserr = true;
                                        error = 'Passwords do not match';
                                      });
                                    } else {
                                      setState(() {
                                        loading = true;
                                      });
                                      EasyLoading.show(
                                          status: 'In progress...');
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
                                                    // RestartWidget.restartApp(
                                                    //     context,
                                                    //     const LoginScreen()),
                                                    GoRouter.of(context)
                                                        .push('/'),
                                                  }
                                                else
                                                  {
                                                    setState(() {
                                                      loading = false;
                                                      iserr = true;
                                                      error =
                                                          '$value : ${value == 400 ? 'Invalid code' : 'Something went wrong'}';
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
