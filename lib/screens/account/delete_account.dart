import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/screens/account/widgets/inputfeild.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:nyoko/widgets/infowidget.dart';
// Your imports remain the same...

class DeleteAccount extends StatefulWidget {
  static const routeName = 'delete_account';

  const DeleteAccount({Key? key}) : super(key: key);

  @override
  State<DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends State<DeleteAccount> {
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? error;
  bool? isError;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: backButton(context)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                "We're sorry to see you go!",
                style: TextStyle(
                    color: ColorConsts.kHeadingsAndLogosColor,
                    fontSize: 22,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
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
                "Your data will be retained for 30 days after account deletion. After this period, it will be permanently deleted if you don't log in to your account.",
                style: TextStyle(
                  fontSize: 14,
                  color: ColorConsts.kBodyTextColor,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 30),
              inputFeildSettings(
                obscureText: false,
                hintText: 'Enter your email',
                controller: _emailController,
                inputType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  cancelBtnCommon(
                    text: 'Cancel',
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  submitBtnCommon(
                      text: 'Submit',
                      onPressed: () {
                        error = null;

                        if (_emailController.text.isNotEmpty) {
                          if (!RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$')
                              .hasMatch(_emailController.text)) {
                            setState(() {
                              error = 'Please add a valid email address';
                              isError = true;
                            });
                          }
                        } else {
                          setState(() {
                            error = 'Please fill all the fields';
                            isError = true;
                          });
                        }
                      }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
