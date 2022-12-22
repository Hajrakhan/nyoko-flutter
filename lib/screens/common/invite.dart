import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/invite.dart';
import 'package:nyoko/providers/common_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/screens/common/widgets/input_feilds.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class InviteScreen extends StatefulWidget {
  static const routeName = '/invite';
  const InviteScreen({super.key});

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  TextEditingController _emailController = TextEditingController();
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
        appBar: AppBar(
          backgroundColor: kBackgroundColor,
          elevation: 0,
          title: TopBar(
            title: 'NYOKO',
            logedIn: false,
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                headingCommon('Spread the word'),
                const SizedBox(height: 20),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                  decoration: BoxDecoration(
                    color: kCommonContainerColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      inputFeildCommon(
                        hintText: 'Email',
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
                      const SizedBox(height: 10),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          cancelBtnCommon(
                              text: 'Cnacel', onPressed: (() => {})),
                          isLoading
                              ? submitBtnCommon(
                                  text: 'Submitting..', onPressed: (() => {}))
                              : submitBtnCommon(
                                  text: 'Submit',
                                  onPressed: () {
                                    isLoading = true;
                                    if (_emailController.text.isNotEmpty) {
                                      Provider.of<Common_P>(context,
                                              listen: false)
                                          .sendInvite(InviteModel(
                                              email: _emailController.text))
                                          .then((value) => {
                                                if (value == 201)
                                                  {
                                                    Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                            builder: (context) =>
                                                                MessageScreen(
                                                                  args:
                                                                      ScreenArguments(
                                                                    title:
                                                                        'Invitation sent',
                                                                    message:
                                                                        'Invitation sent successfully',
                                                                    button:
                                                                        'Home',
                                                                    route:
                                                                        '/home',
                                                                  ),
                                                                )))
                                                  }
                                                else
                                                  {
                                                    Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                            builder: (context) =>
                                                                MessageScreen(
                                                                  args:
                                                                      ScreenArguments(
                                                                    title:
                                                                        'Invitation failed',
                                                                    message:
                                                                        'Invitation failed, please try again',
                                                                    button:
                                                                        'Try again',
                                                                    route:
                                                                        '/invite',
                                                                  ),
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
        bottomNavigationBar: isPhotographer
            ? const AuthBottomBar(currentIndex: 4)
            : const BottomBar(
                currentIndex: 4,
              ));
  }
}
