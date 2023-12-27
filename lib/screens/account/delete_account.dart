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

class DeleteAccount extends StatefulWidget {
  static const routeName = 'delete_account';

  const DeleteAccount({super.key});

  @override
  State<DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends State<DeleteAccount> {
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  int currentIndex = 0;
  String? error;
  bool? isError;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: backButton(context)),
      body: SingleChildScrollView(
          child: Padding(
        padding: const EdgeInsets.only(
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 20,
              ),
              const Text(
                'Deactivate account',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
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
                'All good things must come to an end and we’re sad to see you leave, but we’re thankful that you were here. Please enter your email address to confirm that you want to deactivate your account.',
                style: TextStyle(
                  fontSize: 16,
                  color: ColorConsts.kBodyTextColor,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              inputFeildSettings(
                  hintText: 'Current Email',
                  controller: _emailController,
                  inputType: TextInputType.emailAddress,
                  obscureText: false,
                  validator: Validators.validateEmail),
              const SizedBox(
                height: 30,
              ),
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
                    text: 'Delete',
                    onPressed: () {
                      if (_emailController.text == '') {
                        setState(() {
                          error = 'Please fill all the fields';
                          isError = true;
                        });
                      } else {
                        // Provider.of<ProfileP>(context, listen: false)
                        //     .deleteAccount(_emailController.text);
                        setState(() {
                          error = 'Account Deleted';
                          isError = false;
                        });
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      )),
    );
  }
}
