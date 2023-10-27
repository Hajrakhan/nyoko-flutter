import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/feedback.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/common_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/screens/common/widgets/checkbox.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/screens/common/widgets/input_feilds.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:nyoko/screens/settings/settings.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class FeedBackScreen extends StatefulWidget {
  static const routeName = 'feedback';
  const FeedBackScreen({super.key});

  @override
  State<FeedBackScreen> createState() => _FeedBackScreenState();
}

class _FeedBackScreenState extends State<FeedBackScreen> {
  final TextEditingController _fnameController = TextEditingController();
  final TextEditingController _lnameController = TextEditingController();
  final TextEditingController _questionController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();
  bool isPhotographer = false;
  var is_loading = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _fnameController.dispose();
    _lnameController.dispose();
    _questionController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    bool isLogedin = Provider.of<Authentication>(context).isAuth;
    if (isLogedin) {
      isPhotographer = Provider.of<ProfileP>(context).isPhotographer();
      setState(() {
        is_loading = false;
        isPhotographer = isPhotographer;
      });
    }
    if (!isLogedin) {
      Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
    }
    super.didChangeDependencies();
  }

  Widget build(BuildContext context) {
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
              headingCommon('Share Feedback'),
              const SizedBox(height: 20),
              Container(
                  padding:
                      EdgeInsets.all(AlignmentConstants.paddingInsideCards),
                  decoration: BoxDecoration(
                    color: ColorConsts.kCommonContainerColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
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
                            hintText: 'Explain your question in detail',
                            controller: _detailsController,
                            inputType: TextInputType.text,
                            obscureText: false,
                            maxLines: 5,
                            validator: Validators.detailValidation),
                        const SizedBox(height: 10),
                        checkboxCommon(
                          text: 'Are you a Photographer?',
                          value: isPhotographer,
                          onChanged: (value) {
                            setState(() {
                              isPhotographer = value!;
                            });
                          },
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            cancelBtnCommon(
                                text: 'Cancel', onPressed: (() => {})),
                            is_loading
                                ? submitBtnCommon(
                                    text: 'Submitting', onPressed: () => {})
                                : submitBtnCommon(
                                    text: 'Submit',
                                    onPressed: () {
                                      // EasyLoading.show(status: 'Submitting...');
                                      // if (_fnameController.text.isEmpty ||
                                      //     _lnameController.text.isEmpty ||
                                      //     _questionController.text.isEmpty ||
                                      //     _detailsController.text.isEmpty) {
                                      //   ScaffoldMessenger.of(context)
                                      //       .showSnackBar(
                                      //     const SnackBar(
                                      //       backgroundColor:ColorConsts.kHeadingsAndLogosColor,
                                      //       content: Text(
                                      //           'Please fill all the fields',
                                      //           style: TextStyle(
                                      //               color:Colors.black)),
                                      //     ),
                                      //   );
                                      // } else {
                                      if (_formKey.currentState!.validate()) {
                                        FeedbackModel feedbackModel =
                                            FeedbackModel(
                                          name:
                                              '${_fnameController.text} ${_lnameController.text}',
                                          subject: _questionController.text,
                                          message: _detailsController.text,
                                          email: 'test@gmail.com',
                                        );
                                        Provider.of<Common_P>(context,
                                                listen: false)
                                            .sendFeedback(feedbackModel)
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
                                                                      title:
                                                                          'Thank you',
                                                                      message:
                                                                          'Your message has been sent successfully our team will review it and get back to you as soon as possible',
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
                                                      ScaffoldMessenger.of(
                                                              context)
                                                          .showSnackBar(
                                                        SnackBar(
                                                          backgroundColor:
                                                              ColorConsts
                                                                  .kHeadingsAndLogosColor,
                                                          content: Text(
                                                              'Something went wrong please try again $value',
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .black)),
                                                        ),
                                                      )
                                                    }
                                                });
                                        // }
                                      }
                                    }),
                          ],
                        )
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
