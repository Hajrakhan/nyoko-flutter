import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/screens/account/widgets/inputfeild.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';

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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Deactivate Account'),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
          child: Padding(
        padding: const EdgeInsets.only(
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: Container(
          padding: const EdgeInsets.all(AlignmentConstants.paddingInsideCards),
          decoration: BoxDecoration(
            color: ColorConsts.kCardsColor,
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                headingCommon('Deactivate Account'),
                const SizedBox(
                  height: 20,
                ),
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
                  height: 20,
                ),
                inputFeildSettings(
                    hintText: 'Current Email',
                    controller: _emailController,
                    inputType: TextInputType.emailAddress,
                    obscureText: false,
                    validator: Validators.validateEmail),
                const SizedBox(
                  height: 20,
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
                        if (_formKey.currentState!.validate()) {
                          // Provider.of<ProfileP>(context, listen: false)
                          //     .deleteAccount(_emailController.text);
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
        ),
      )),
    );
  }
}
