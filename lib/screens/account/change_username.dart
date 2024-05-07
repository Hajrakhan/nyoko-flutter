import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/account/widgets/inputfeild.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';

class ChangeUsername extends StatefulWidget {
  const ChangeUsername({super.key});

  @override
  State<ChangeUsername> createState() => _ChangeUsernameState();
}

class _ChangeUsernameState extends State<ChangeUsername> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _repeatUsernameController =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();
  int currentIndex = 0;
  bool showPassword = false;

  String? error;
  bool? isError;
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
                  error != null
                      ? Container(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InfoWidget(
                            content: error!,
                            type: isError == true
                                ? AppString.error
                                : AppString.success,
                          ),
                        )
                      : const SizedBox.shrink(),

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
                      validator: Validators.usernameValidation),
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
                            _usernameController.text =
                                _usernameController.text!.trim();
                            RegExp usernameRegex =
                                RegExp(r'^[a-zA-Z0-9_\,.]{8,20}$');
                            //validate the form
                            if (_usernameController.text.isEmpty) {
                              setState(() {
                                isError = true;
                                error = 'Please add your username';
                              });
                            } else if (_repeatUsernameController.text.isEmpty) {
                              setState(() {
                                isError = true;
                                error = 'Please add your password';
                              });
                            } else if (!usernameRegex
                                .hasMatch(_usernameController.text)) {
                              setState(() {
                                error = 'Please enter a valid username';
                                isError = true;
                              });
                            } else {
                              FocusScope.of(context).unfocus();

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
                                            setState(() {
                                              isError = false;
                                              error =
                                                  'Username updated successfully';
                                            })
                                          }
                                        else
                                          {
                                            EasyLoading.dismiss(),
                                            //json decode the value['message'] and get the error message

                                            setState(() {
                                              isError = true;
                                              error = json.decode(
                                                  value['message']
                                                      .toString())['error'];
                                            })
                                          },
                                      });
                            }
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
