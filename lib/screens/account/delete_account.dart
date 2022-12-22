import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/account/widgets/inputfeild.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class DeleteAccount extends StatefulWidget {
  static const routeName = '/delete_account';
  const DeleteAccount({super.key});

  @override
  State<DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends State<DeleteAccount> {
  TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    return Scaffold(
        appBar: AppBar(
          backgroundColor: kBackgroundColor,
          elevation: 0,
          title: TopBar(
            title: 'NYOKO',
            logedIn: false,
          ),
        ),
        body: SingleChildScrollView(
            child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: kCommonContainerColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                headingCommon('Permanently Delete Account'),
                const SizedBox(
                  height: 20,
                ),
                const Text(
                  'All good things must come to an end and we’re sad to see you leave, but we’re thankful that you were here. Deleting your account means that all your data will be wiped out from our database after 30 days. Within this period, you can re-join at any time and your account will be re-stored. Take care.',
                  style: TextStyle(
                    fontSize: 16,
                    color: kAccentColor,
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
                  validator: (value) {
                    if (value.isEmpty) {
                      return 'Please enter your email';
                    }
                    return null;
                  },
                ),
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
        )),
        bottomNavigationBar: isPhotographer
            ? const AuthBottomBar(currentIndex: 4)
            : const BottomBar(
                currentIndex: 4,
              ));
  }
}
