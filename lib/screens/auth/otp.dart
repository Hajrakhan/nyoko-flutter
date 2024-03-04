import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:nyoko/widgets/infowidget.dart';

class OtpVerificationScreen extends StatefulWidget {
  static String routeName = 'otp-screen';
  final String? email;
  final String? password;
  const OtpVerificationScreen({super.key, this.email, this.password});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final FocusNode _focusNode1 = FocusNode();
  final FocusNode _focusNode2 = FocusNode();
  final FocusNode _focusNode3 = FocusNode();
  final FocusNode _focusNode4 = FocusNode();
  final FocusNode _focusNode5 = FocusNode();
  final FocusNode _focusNode6 = FocusNode();
  String? error;
  bool? isError;
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    _focusNode1.dispose();
    _focusNode2.dispose();
    _focusNode3.dispose();
    _focusNode4.dispose();
    _focusNode5.dispose();
    _focusNode6.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'OTP Verification',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(
            height: 60,
          ),

          error != null
              ? Container(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InfoWidget(
                    content: error!,
                    type: isError == true ? 'error' : 'success',
                  ),
                )
              : const SizedBox.shrink(),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: TextStyle(
                  fontSize: 15,
                  fontFamily: kFontFamily,
                  color: ColorConsts.kBodyTextColor),
              children: [
                TextSpan(
                  text: 'Please enter the verification code sent to ',
                ),
                TextSpan(
                  text: '${widget.email}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(
            height: 30,
          ),
          // otp inputs
          Form(
            key: _formKey,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                6,
                (index) => SizedBox(
                  width: 50,
                  child: TextField(
                    controller: _otpControllers[index],
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      focusColor: ColorConsts.kHeadingsAndLogosColor,
                      fillColor: ColorConsts.kHeadingsAndLogosColor,
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Colors.white, // Change the color to white
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Colors.white, // Change the color to white
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: ColorConsts.kHeadingsAndLogosColor,
                        ),
                      ),
                    ),
                    onChanged: (value) {
                      if (value.length == 1) {
                        switch (index) {
                          case 0:
                            FocusScope.of(context).requestFocus(_focusNode2);
                            break;
                          case 1:
                            FocusScope.of(context).requestFocus(_focusNode3);
                            break;
                          case 2:
                            FocusScope.of(context).requestFocus(_focusNode4);
                            break;
                          case 3:
                            FocusScope.of(context).requestFocus(_focusNode5);
                            break;
                          case 4:
                            FocusScope.of(context).requestFocus(_focusNode6);
                            break;
                          case 5:
                            _focusNode6.unfocus();
                            break;
                        }
                      }
                    },
                    focusNode: _getFocusNode(index),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          // resend otp button
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Didn't recieve OTP?",
                style: TextStyle(
                    fontFamily: kFontFamily,
                    fontSize: 12,
                    color: ColorConsts.kBodyTextColor),
              ),
              TextButton(
                onPressed: () {
                  Auth.resendActivation(widget.email!).then((value) => {
                        if (value.statusCode == 200)
                          {
                            setState(() {
                              isError = false;

                              error = 'OTP sent';
                            })
                          }
                        else
                          {
                            setState(() {
                              isError = true;

                              error = value.body;
                            })
                          }
                      });
                },
                child: Text('Resend OTP'),
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          // verify button
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.9,
            child: buttonCustom(
              title: 'Verify',
              onPressed: () {
                EasyLoading.show(status: 'Verifying...');
                // handle verify button press
                if (_otpControllers
                    .every((element) => element.text.isNotEmpty)) {
                  Auth.verifyEmail(
                    //email and otp
                    widget.email!,
                    _otpControllers.map((controller) => controller.text).join(),
                  ).then((value) => {
                        if (value == 200)
                          {
                            if (widget.password != null)
                              {
                                EasyLoading.show(status: 'Logging in...'),
                                Auth.login(
                                  widget.email!,
                                  widget.password!,
                                ).then((value) => {
                                      if (value == 200)
                                        {
                                          EasyLoading.dismiss(),
                                          // RestartWidget.restartApp(
                                          //     context, const HomeScreen()),
                                          GoRouter.of(context)
                                              .pushReplacement('/')
                                        }
                                      else
                                        {
                                          EasyLoading.dismiss(),
                                          EasyLoading.showError(
                                            'Login failed',
                                          ),
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text('Login failed'),
                                            ),
                                          )
                                        }
                                    })
                              }
                            else
                              {
                                EasyLoading.dismiss(),
                                GoRouter.of(context).pushReplacement(
                                    '/${LoginScreen.routeName}')
                              }
                          }
                        else
                          {
                            EasyLoading.dismiss(),
                            setState(() {
                              isError = true;

                              error = 'OTP verification failed';
                            })
                          }
                      });
                } else {
                  EasyLoading.dismiss();

                  setState(() {
                    isError = true;

                    error = 'OTP Required';
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  FocusNode _getFocusNode(int index) {
    switch (index) {
      case 0:
        return _focusNode1;
      case 1:
        return _focusNode2;
      case 2:
        return _focusNode3;
      case 3:
        return _focusNode4;
      case 4:
        return _focusNode5;
      case 5:
        return _focusNode6;

      default:
        return _focusNode1;
    }
  }
}
