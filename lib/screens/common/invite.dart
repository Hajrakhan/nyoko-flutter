import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/invite.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/common_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/screens/common/widgets/input_feilds.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:nyoko/screens/settings/settings.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class InviteScreen extends StatefulWidget {
  static const routeName = 'invite';
  const InviteScreen({super.key});

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  final TextEditingController _emailController = TextEditingController();
  bool isPhotographer = false;
  bool isLoading = false;
  String? error;
  bool? isError;
  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var isPhotographerbar =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    return Scaffold(
      appBar: AppBar(
        leading: backButton(context),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(
              top: 20,
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Spread the word',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 30),
              Column(
                children: [
                  error != null
                      ? Container(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InfoWidget(
                            content: error!,
                            type: isError == true ? 'error' : 'success',
                          ),
                        )
                      : const SizedBox.shrink(),
                  inputFeildCommon(
                      hintText: 'Email Address',
                      controller: _emailController,
                      inputType: TextInputType.emailAddress,
                      obscureText: false,
                      validator: Validators.validateEmail),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      cancelBtnCommon(
                          text: 'Cancel',
                          onPressed: (() => {Navigator.of(context).pop()})),
                      isLoading
                          ? submitBtnCommon(
                              text: 'Submitting..', onPressed: (() => {}))
                          : submitBtnCommon(
                              text: 'Submit',
                              onPressed: () {
                                if (_emailController.text.isNotEmpty) {
                                  EasyLoading.show(status: 'Inviting...');

                                  Provider.of<Common_P>(context, listen: false)
                                      .sendInvite(InviteModel(
                                          email: _emailController.text))
                                      .then((value) => {
                                            if (value == 201)
                                              {
                                                EasyLoading.dismiss(),
                                                Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                        builder: (context) =>
                                                            MessageScreen(
                                                              args:
                                                                  ScreenArguments(
                                                                message2: null,
                                                                title:
                                                                    'Invitation sent',
                                                                message:
                                                                    'Invitation sent successfully',
                                                                button: 'Back',
                                                                route: SettingsScreen(
                                                                    isPhotographer:
                                                                        Provider.of<ProfileP>(context)
                                                                            .isVerifiedPhotographer(),
                                                                    isAbleToRequest:
                                                                        Provider.of<ProfileP>(context)
                                                                            .ableToRequest,
                                                                    isLogedIn: Provider.of<Authentication>(
                                                                            context)
                                                                        .isAuth),
                                                              ),
                                                            )))
                                              }
                                            else
                                              {
                                                EasyLoading.dismiss(),
                                                Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                        builder: (context) =>
                                                            MessageScreen(
                                                              args: ScreenArguments(
                                                                  message2:
                                                                      null,
                                                                  title:
                                                                      'Invitation failed',
                                                                  message:
                                                                      'Invitation failed, please try again',
                                                                  button:
                                                                      'Try again',
                                                                  route:
                                                                      const InviteScreen()),
                                                            )))
                                              }
                                          });
                                } else {
                                  setState(() {
                                    isError = true;
                                    error =
                                        'Please fill out all required fields';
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
