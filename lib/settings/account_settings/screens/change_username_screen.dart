import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/settings/account_settings/payment/widgets/inputfeild.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:provider/provider.dart';

class ChangeUsernameScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    AccountController accountController = Get.put(AccountController());
    ProfileController profileController = Get.put(ProfileController());
    profileController.getProfile();
    return Scaffold(
      appBar: AppBar(leading: backButton(context)),
      body: Padding(
        padding: const EdgeInsets.only(
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: GestureDetector(
          onTap: (() => FocusScope.of(context).unfocus()),
          onHorizontalDragDown: (o) => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            child: Obx(
              () => Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  ReusedWidgets.headingWidget(AppString.changeUsernameHeading),
                  const SizedBox(height: 20),
                  accountController.error.value != ""
                      ? Container(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InfoWidget(
                            content: accountController.error.value,
                            type: accountController.isError.value == true
                                ? AppString.error
                                : AppString.success,
                          ),
                        )
                      : const SizedBox.shrink(),
                  profileController.isLoading.value == false
                      ? Text(
                          'Current Username: ${profileController.profile.value.username}',
                          style: const TextStyle(
                            color: ColorConsts.kBodyTextColor,
                            fontSize: 16,
                          ),
                        )
                      : const Text(
                          'Current Username: ',
                          style: TextStyle(
                            color: ColorConsts.kBodyTextColor,
                            fontSize: 16,
                          ),
                        ),
                  const SizedBox(height: 20),
                  inputField(
                      title: TextFieldHint.currentPassword,
                      controller: accountController.passwordController,
                      obscureText:
                          accountController.showPassword.value ? false : true,
                      trailingIcon: GestureDetector(
                        onTap: accountController.onIconClick,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 5, top: 5),
                          child: Icon(
                            accountController.showPassword.value
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.grey,
                            size: 20,
                          ),
                        ),
                      ),
                      inputType: TextInputType.visiblePassword,
                      validator: Validators.passwordValidation),
                  const SizedBox(height: 20),
                  inputField(
                      title: TextFieldHint.newUsername,
                      controller: accountController.usernameController,
                      obscureText: false,
                      inputType: TextInputType.emailAddress,
                      validator: Validators.passwordValidation),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SettingButtons.cancelBtnCommon(
                          text: 'Cancel',
                          onPressed: () => accountController.onCancel(context)),
                      SettingButtons.submitBtnCommon(
                          text: 'Submit',
                          onPressed: () =>
                              accountController.onChangeUsername(context))
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


// class ChangeUsername extends StatefulWidget {
//   const ChangeUsername({super.key});

//   @override
//   State<ChangeUsername> createState() => _ChangeUsernameState();
// }

// class _ChangeUsernameState extends State<ChangeUsername> {
  
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         leading: backButton(context),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.only(
//               left: AlignmentConstants.horizontalPadding,
//               right: AlignmentConstants.horizontalPadding),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.start,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const SizedBox(height: 20),
              
//               Column(
//                 children: [
//                   //show old username
//                   const SizedBox(height: 20),
                  
//                   FutureBuilder(
//                     future: Provider.of<ProfileP>(context).getProfile(),
//                     builder: (context, snapshot) {
//                       if (snapshot.hasData) {
//                         return Text(
//                           'Current Username: ${snapshot.data!.username}',
//                           style: const TextStyle(
//                             color: ColorConsts.kBodyTextColor,
//                             fontSize: 16,
//                           ),
//                         );
//                       } else {
//                         return const Text(
//                           'Current Username: ',
//                           style: TextStyle(
//                             color: ColorConsts.kBodyTextColor,
//                             fontSize: 16,
//                           ),
//                         );
//                       }
//                     },
//                   ),

//                   const SizedBox(height: 20),

//                   inputFeildSettings(
//                       hintText: 'New Username',
//                       controller: _usernameController,
//                       inputType: TextInputType.emailAddress,
//                       obscureText: false,
//                       validator: Validators.usernameValidation),
//                   const SizedBox(height: 20),
//                   inputFeildSettings(
//                       hintText: 'Verify  Password',
//                       controller: _repeatUsernameController,
//                       inputType: TextInputType.visiblePassword,
//                       obscureText: !showPassword,
//                       maxLines: 1,
//                       suffixIcon: IconButton(
//                         icon: Icon(
//                           showPassword
//                               ? Icons.visibility
//                               : Icons.visibility_off,
//                           color: ColorConsts.kHeadingsAndLogosColor,
//                         ),
//                         onPressed: () {
//                           setState(() {
//                             showPassword = !showPassword;
//                           });
//                         },
//                       ),
//                       validator: Validators.passwordValidation),
//                   const SizedBox(height: 30),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       cancelBtnCommon(
//                           text: 'Cancel',
//                           onPressed: (() => {
//                                 Navigator.of(context).pop(),
//                               })),
//                       submitBtnCommon(
//                           text: 'Submit',
//                           onPressed: () {
//                             _usernameController.text =
//                                 _usernameController.text!.trim();
//                             RegExp usernameRegex =
//                                 RegExp(r'^[a-zA-Z0-9_\,.]{8,20}$');
//                             //validate the form
//                             if (_usernameController.text.isEmpty) {
//                               setState(() {
//                                 isError = true;
//                                 error = 'Please add your username';
//                               });
//                             } else if (_repeatUsernameController.text.isEmpty) {
//                               setState(() {
//                                 isError = true;
//                                 error = 'Please add your password';
//                               });
//                             } else if (!usernameRegex
//                                 .hasMatch(_usernameController.text)) {
//                               setState(() {
//                                 error = 'Please enter a valid username';
//                                 isError = true;
//                               });
//                             } else {
//                               FocusScope.of(context).unfocus();

//                               EasyLoading.show(status: 'Loading...');
//                               Provider.of<ProfileP>(context, listen: false)
//                                   .updateUsername(
//                                     _usernameController.text,
//                                     _repeatUsernameController.text,
//                                   )
//                                   .then((value) => {
//                                         //value is dy namic with {status: int, message: String}
//                                         if (value['status'] == 200)
//                                           {
//                                             EasyLoading.dismiss(),
//                                             setState(() {
//                                               isError = false;
//                                               error =
//                                                   'Username updated successfully';
//                                             })
//                                           }
//                                         else
//                                           {
//                                             EasyLoading.dismiss(),
//                                             //json decode the value['message'] and get the error message

//                                             setState(() {
//                                               isError = true;
//                                               error = json.decode(
//                                                   value['message']
//                                                       .toString())['error'];
//                                             })
//                                           },
//                                       });
//                             }
//                           }),
//                     ],
//                   )
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

