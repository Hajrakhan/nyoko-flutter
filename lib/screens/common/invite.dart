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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(
              top: AlignmentConstants.topPadding,
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              headingCommon('Spread the word'),
              const SizedBox(height: 20),
              Container(
                padding:
                    const EdgeInsets.all(AlignmentConstants.paddingInsideCards),
                decoration: BoxDecoration(
                  color: ColorConsts.kCommonContainerColor,
                  borderRadius:
                      BorderRadius.circular(AlignmentConstants.borderRadius),
                ),
                child: Column(
                  children: [
                    inputFeildCommon(
                        hintText: 'Email',
                        controller: _emailController,
                        inputType: TextInputType.emailAddress,
                        obscureText: false,
                        validator: Validators.validateEmail),
                    const SizedBox(height: 10),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        cancelBtnCommon(text: 'Cancel', onPressed: (() => {})),
                        isLoading
                            ? submitBtnCommon(
                                text: 'Submitting..', onPressed: (() => {}))
                            : submitBtnCommon(
                                text: 'Submit',
                                onPressed: () {
                                  EasyLoading.show(status: 'Inviting...');
                                  isLoading = true;
                                  if (_emailController.text.isNotEmpty) {
                                    Provider.of<Common_P>(context,
                                            listen: false)
                                        .sendInvite(InviteModel(
                                            email: _emailController.text))
                                        .then((value) => {
                                              if (value == 201)
                                                {
                                                  EasyLoading.dismiss(),
                                                  Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                          builder:
                                                              (context) =>
                                                                  MessageScreen(
                                                                    args:
                                                                        ScreenArguments(
                                                                      title:
                                                                          'Invitation sent',
                                                                      message:
                                                                          'Invitation sent successfully',
                                                                      button:
                                                                          'Back',
                                                                      route: SettingsScreen(
                                                                          isPhotographer: Provider.of<ProfileP>(context)
                                                                              .isVerifiedPhotographer(),
                                                                          isAbleToRequest: Provider.of<ProfileP>(context)
                                                                              .ableToRequest,
                                                                          isLogedIn:
                                                                              Provider.of<Authentication>(context).isAuth),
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
                                  }
                                }),
                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
