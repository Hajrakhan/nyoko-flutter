import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

class VerifyAcoountScreen extends StatefulWidget {
  const VerifyAcoountScreen({super.key});

  @override
  State<VerifyAcoountScreen> createState() => _VerifyAcoountScreenState();
}

class _VerifyAcoountScreenState extends State<VerifyAcoountScreen> {
  //conytroller
  TextEditingController _otpController = TextEditingController();
  Key _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Verify Your Email'),
      ),
      body: Column(
        children: [
          Text('Please enter the OTP String sent to your email'),
          SizedBox(
            height: 20,
          ),
          //make TextFields for otp input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Form(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: TextFormField(
                controller: _otpController,
                textCapitalization: TextCapitalization.sentences,
                keyboardAppearance: Brightness.dark,
                keyboardType: TextInputType.text,
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter OTP';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  //background color of the text field
                  fillColor: ColorConsts.kInputFieldColor,
                  filled: true,
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: ColorConsts.kInputFieldColor,
                    ),
                  ),
                  suffixStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: kFontFamily,
                    letterSpacing: 1,
                    color: ColorConsts.kHeadingsAndLogosColor,
                    height: 1.2,
                  ),
                  hintText: 'OTP',
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.red,
                    ),
                  ),
                  hintStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: kFontFamily,
                    letterSpacing: 1,
                    color: ColorConsts.kHeadingsAndLogosColor,
                    height: 1.2,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: ColorConsts.kInputFieldColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 20,
          ),
          TextButton(
            onPressed: () {},
            child: Text('Resend OTP'),
          ),
          SizedBox(
            height: 10,
          ),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: buttonCustom(
                  title: _isLoading ? 'Loading...' : 'Verify',
                  onPressed: () {
                    if (_otpController.text.isEmpty) {
                      return;
                    }
                    //get uid after + sign
                    var uid = _otpController.text.split('+')[1];
                    var otp = _otpController.text.split('+')[0];
                    Auth.verifyEmail(otp, uid).then((value) => {
                          if (value == 200)
                            {}
                          else
                            {
                              GoRouter.of(context)
                                  .push('/${LoginScreen.routeName}')
                            }
                        });
                  }))
        ],
      ),
    );
  }
}
