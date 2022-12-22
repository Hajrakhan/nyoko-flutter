import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/contactus.dart';
import 'package:nyoko/providers/common_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/screens/common/widgets/checkbox.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/screens/common/widgets/input_feilds.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class ContactUs extends StatefulWidget {
  static const routeName = '/contactUs';
  const ContactUs({super.key});

  @override
  State<ContactUs> createState() => _ContactUsState();
}

class _ContactUsState extends State<ContactUs> {
  TextEditingController _emailController = TextEditingController();
  TextEditingController _fnameController = TextEditingController();
  TextEditingController _lnameController = TextEditingController();
  TextEditingController _questionController = TextEditingController();
  TextEditingController _detailsController = TextEditingController();
  bool isCritical = false;
  bool is_loading = false;
  @override
  void dispose() {
    _emailController.dispose();
    _fnameController.dispose();
    _lnameController.dispose();
    _questionController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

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
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                headingCommon('Need Help?'),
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
                      inputFeildCommon(
                        hintText: 'First Name',
                        controller: _fnameController,
                        inputType: TextInputType.name,
                        obscureText: false,
                        validator: (value) {
                          if (value.isEmpty) {
                            return 'Please enter your first name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      inputFeildCommon(
                        hintText: 'Last Name',
                        controller: _lnameController,
                        inputType: TextInputType.name,
                        obscureText: false,
                        validator: (value) {
                          if (value.isEmpty) {
                            return 'Please enter your last name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      inputFeildCommon(
                        hintText: 'What is your question about?',
                        controller: _questionController,
                        inputType: TextInputType.text,
                        obscureText: false,
                        validator: (value) {
                          if (value.isEmpty) {
                            return 'Please enter your question';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      inputFeildCommon(
                        hintText: 'Explain your question in detail',
                        controller: _detailsController,
                        inputType: TextInputType.text,
                        obscureText: false,
                        maxLines: 5,
                        validator: (value) {
                          if (value.isEmpty) {
                            return 'Please enter your details';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      checkboxCommon(
                        text: 'Are you a Photographer?',
                        value: isCritical,
                        onChanged: (value) {
                          setState(() {
                            isCritical = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          cancelBtnCommon(
                              text: 'Cnacel',
                              onPressed: (() => {
                                    Navigator.of(context).pop(),
                                  })),
                          is_loading
                              ? submitBtnCommon(
                                  text: 'Submitting', onPressed: () => {})
                              : submitBtnCommon(
                                  text: 'Submit',
                                  onPressed: () {
                                    if (_emailController.text.isEmpty ||
                                        _fnameController.text.isEmpty ||
                                        _lnameController.text.isEmpty ||
                                        _questionController.text.isEmpty ||
                                        _detailsController.text.isEmpty) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          backgroundColor: kSecondaryColor,
                                          content: Text(
                                              'Please fill all the fields',
                                              style: TextStyle(
                                                  color: Colors.black)),
                                        ),
                                      );
                                    } else {
                                      ContactUsModel contactUsModel =
                                          ContactUsModel(
                                        name:
                                            '${_fnameController.text} ${_lnameController.text}',
                                        email: _emailController.text,
                                        subject: _questionController.text,
                                        message: _detailsController.text,
                                      );
                                      Provider.of<Common_P>(context,
                                              listen: false)
                                          .contactUs(contactUsModel)
                                          .then((value) => {
                                                Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                        builder: (context) =>
                                                            MessageScreen(
                                                              args:
                                                                  ScreenArguments(
                                                                title:
                                                                    'Thank you',
                                                                message:
                                                                    'Your message has been sent successfully our team will review it and get back to you as soon as possible',
                                                                button: 'Home',
                                                                route: '/home',
                                                              ),
                                                            )))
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
