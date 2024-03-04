import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/screens/auth/signup.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';

class SignupInvitationCodeScreen extends StatefulWidget {
  static String routeName = 'sign-up-invitation';
  final String? email;
  final String? password;
  const SignupInvitationCodeScreen({super.key, this.email, this.password});

  @override
  State<SignupInvitationCodeScreen> createState() =>
      _SignupInvitationCodeScreenState();
}

class _SignupInvitationCodeScreenState
    extends State<SignupInvitationCodeScreen> {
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
      appBar: AppBar(),
      body: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 10,
            ),
            const Text(
              'Your invite code',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  fontFamily: kFontFamily),
            ),
            const SizedBox(
              height: 20,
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
            const Text(
              'To get started. enter the 6-digit invite code sent to your email address.',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                fontFamily: kFontFamily,
                color: ColorConsts.kBodyTextColor,
              ),
            ),
            const SizedBox(
              height: 40,
            ),
            // otp inputs
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                6,
                (index) => SizedBox(
                  width: 50,
                  height: 59,
                  child: TextField(
                    controller: _otpControllers[index],
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    cursorHeight: 30,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w600,
                      color: ColorConsts.kTextColor,
                    ),

                    cursorColor: ColorConsts.kTextColor,
                    //do not allow user to enter characters
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    textAlign: TextAlign.center,

                    decoration: const InputDecoration(
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                      focusColor: ColorConsts.kCardsColor,
                      fillColor: ColorConsts.kCardsColor,
                      counterText: '',
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.transparent,
                        ),
                        borderRadius: BorderRadius.all(
                          Radius.circular(12),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.transparent,
                        ),
                        borderRadius: BorderRadius.all(
                          Radius.circular(12),
                        ),
                      ),
                      filled: true,
                    ),
                    onChanged: (value) {
                      if (value.length == 1) {
                        switch (index) {
                          case 0:
                            FocusScope.of(context).requestFocus(_focusNode2);
                            break;
                          case 1:
                            //if backspace is pressed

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
            const SizedBox(
              height: 40,
            ),
            // resend otp button

            // verify button
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.9,
              child: buttonCustom(
                title: 'Next',
                onPressed: () {
                  isError = null;
                  error = null;
                  EasyLoading.show(status: 'Verifying Invitation Code');
                  Provider.of<Authentication>(context, listen: false)
                      .verifyInvite(
                    _otpControllers
                        .map((controller) => controller.text)
                        .toList()
                        .join(),
                  )
                      .then((value) {
                    if (value == 200) {
                      EasyLoading.dismiss();
                      GoRouter.of(context)
                          .pushReplacement('/${SignUpScreen.routeName}');
                    } else {
                      EasyLoading.dismiss();
                      setState(() {
                        isError = true;
                        error = 'Please enter a valid invitation code';
                      });
                    }
                  });
                  EasyLoading.dismiss();
                },
              ),
            ),
          ],
        ),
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
