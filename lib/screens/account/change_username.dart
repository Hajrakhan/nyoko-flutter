import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/account/widgets/inputfeild.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:provider/provider.dart';

class ChangeUsername extends StatefulWidget {
  static const routeName = 'change_username';
  const ChangeUsername({super.key});

  @override
  State<ChangeUsername> createState() => _ChangeUsernameState();
}

class _ChangeUsernameState extends State<ChangeUsername> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _repeatUsernameController =
      TextEditingController();
  int currentIndex = 0;
  bool showPassword = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: backButton(context),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Add new username',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              ),
              Column(
                children: [
                  //show old username
                  const SizedBox(height: 20),

                  FutureBuilder(
                    future: Provider.of<ProfileP>(context).getProfile(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Text(
                          'Current Username: ${snapshot.data!.username}',
                          style: const TextStyle(
                            color: ColorConsts.kBodyTextColor,
                            fontSize: 16,
                          ),
                        );
                      } else {
                        return const Text(
                          'Current Username: ',
                          style: TextStyle(
                            color: ColorConsts.kBodyTextColor,
                            fontSize: 16,
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 20),

                  inputFeildSettings(
                      hintText: 'New Username',
                      controller: _usernameController,
                      inputType: TextInputType.emailAddress,
                      obscureText: false,
                      validator: Validators.validateEmail),
                  const SizedBox(height: 20),
                  inputFeildSettings(
                      hintText: 'Verify  Password',
                      controller: _repeatUsernameController,
                      inputType: TextInputType.visiblePassword,
                      obscureText: !showPassword,
                      maxLines: 1,
                      suffixIcon: IconButton(
                        icon: Icon(
                          showPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: ColorConsts.kHeadingsAndLogosColor,
                        ),
                        onPressed: () {
                          setState(() {
                            showPassword = !showPassword;
                          });
                        },
                      ),
                      validator: Validators.passwordValidation),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      cancelBtnCommon(
                          text: 'Cancel',
                          onPressed: (() => {
                                Navigator.of(context).pop(),
                              })),
                      submitBtnCommon(
                          text: 'Submit',
                          onPressed: () {
                            //validate the form
                            if (_usernameController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please enter your username',
                                  ),
                                ),
                              );
                              return;
                            }
                            if (_repeatUsernameController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please enter your password',
                                  ),
                                ),
                              );
                              return;
                            }
                            EasyLoading.show(status: 'Loading...');
                            Provider.of<ProfileP>(context, listen: false)
                                .updateUsername(
                                  _usernameController.text,
                                  _repeatUsernameController.text,
                                )
                                .then((value) => {
                                      //value is dy namic with {status: int, message: String}
                                      if (value['status'] == 200)
                                        {
                                          EasyLoading.dismiss(),
                                          EasyLoading.showSuccess(
                                              'Username changed successfully'),
                                          Navigator.of(context).pop(),
                                        }
                                      else
                                        {
                                          EasyLoading.dismiss(),
                                          //json decode the value['message'] and get the error message
                                          EasyLoading.showError(
                                            json.decode(value['message']
                                                .toString())['error'],
                                          ),
                                        },
                                    });
                          }),
                    ],
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
