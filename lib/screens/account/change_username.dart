import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/account/widgets/inputfeild.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class ChangeUsername extends StatefulWidget {
  static const routeName = '/change_username';
  const ChangeUsername({super.key});

  @override
  State<ChangeUsername> createState() => _ChangeUsernameState();
}

class _ChangeUsernameState extends State<ChangeUsername> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _newEmailController = TextEditingController();
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    bool isLoading = false;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kBackgroundColor,
        elevation: 0,
        title: TopBar(
          title: 'Update Username',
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
              headingCommon('Update Username'),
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
                    //show old username
                    FutureBuilder(
                      future: Provider.of<ProfileP>(context).getProfile(),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          return Text(
                            'Current Username: ${snapshot.data!.username}',
                            style: const TextStyle(
                              color: kTextColor,
                              fontSize: 16,
                            ),
                          );
                        } else {
                          return const Text(
                            'Current Username: ',
                            style: TextStyle(
                              color: kTextColor,
                              fontSize: 16,
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 10),

                    inputFeildSettings(
                      hintText: 'New Username',
                      controller: _newEmailController,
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
                    inputFeildSettings(
                      hintText: 'Verify  Password',
                      controller: _emailController,
                      inputType: TextInputType.visiblePassword,
                      obscureText: true,
                      maxLines: 1,
                      validator: (value) {
                        if (value.isEmpty) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        cancelBtnCommon(text: 'Cancel', onPressed: (() => {})),
                        isLoading
                            ? submitBtnCommon(
                                text: 'Submitting..', onPressed: (() => {}))
                            : submitBtnCommon(text: 'Submit', onPressed: () {}),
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
