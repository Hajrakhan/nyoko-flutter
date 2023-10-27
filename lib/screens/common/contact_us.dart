import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/contactus.dart';
import 'package:nyoko/providers/common_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/screens/common/widgets/checkbox.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/screens/common/widgets/input_feilds.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

import '../../Utils/validators.dart';

class ContactUs extends StatefulWidget {
  static const routeName = 'contactUs';
  const ContactUs({super.key});

  @override
  State<ContactUs> createState() => _ContactUsState();
}

class _ContactUsState extends State<ContactUs> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _fnameController = TextEditingController();
  final TextEditingController _lnameController = TextEditingController();
  final TextEditingController _questionController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();
  bool isCritical = false;
  final _formKey = GlobalKey<FormState>();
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
              headingCommon('Need Help?'),
              const SizedBox(height: 20),
              Container(
                padding:
                    const EdgeInsets.all(AlignmentConstants.paddingInsideCards),
                decoration: BoxDecoration(
                  color: ColorConsts.kCommonContainerColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      inputFeildCommon(
                          hintText: 'Email',
                          controller: _emailController,
                          inputType: TextInputType.emailAddress,
                          obscureText: false,
                          validator: Validators.validateEmail),
                      const SizedBox(height: 10),
                      inputFeildCommon(
                          hintText: 'First Name',
                          controller: _fnameController,
                          inputType: TextInputType.name,
                          obscureText: false,
                          validator: Validators.validateFirstName),
                      const SizedBox(height: 10),
                      inputFeildCommon(
                          hintText: 'Last Name',
                          controller: _lnameController,
                          inputType: TextInputType.name,
                          obscureText: false,
                          validator: Validators.validateLastName),
                      const SizedBox(height: 10),
                      inputFeildCommon(
                          hintText: 'What is your question about?',
                          controller: _questionController,
                          inputType: TextInputType.text,
                          obscureText: false,
                          validator: Validators.questionValidation),
                      const SizedBox(height: 10),
                      inputFeildCommon(
                          hintText: 'Provide additional information here...',
                          controller: _detailsController,
                          inputType: TextInputType.text,
                          obscureText: false,
                          maxLines: 5,
                          validator: Validators.detailValidation),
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
                              text: 'Cancel',
                              onPressed: (() => {
                                    Navigator.of(context).pop(),
                                  })),
                          is_loading
                              ? submitBtnCommon(
                                  text: 'Submitting', onPressed: () => {})
                              : submitBtnCommon(
                                  text: 'Submit',
                                  onPressed: () {
                                    // if (_emailController.text.isEmpty ||
                                    //     _fnameController.text.isEmpty ||
                                    //     _lnameController.text.isEmpty ||
                                    //     _questionController.text.isEmpty ||
                                    //     _detailsController.text.isEmpty) {
                                    //   ScaffoldMessenger.of(context).showSnackBar(
                                    //     const SnackBar(
                                    //       backgroundColor:ColorConsts.kHeadingsAndLogosColor,
                                    //       content: Text(
                                    //           'Please fill all the fields',
                                    //           style:
                                    //               TextStyle(color:Colors.black)),
                                    //     ),
                                    //   );
                                    // }
                                    if (_formKey.currentState!.validate()) {
                                      EasyLoading.show(status: 'Submitting...');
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
                                                EasyLoading.dismiss(),
                                                Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                        builder: (context) =>
                                                            MessageScreen(
                                                              args: ScreenArguments(
                                                                  title:
                                                                      'Thank you',
                                                                  message:
                                                                      'Your message has been sent successfully. Our team will review it and get back to you as soon as possible.',
                                                                  button:
                                                                      'Home',
                                                                  route:
                                                                      HomeScreen()),
                                                            )))
                                              });
                                    }
                                  }),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
