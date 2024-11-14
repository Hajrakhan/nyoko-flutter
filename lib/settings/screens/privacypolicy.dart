import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:nyoko/Utils/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/random.dart' as js;

//
class PrivacyPolicy extends StatefulWidget {
  const PrivacyPolicy({super.key});

  @override
  State<PrivacyPolicy> createState() => _PrivacyPolicyState();
}

class _PrivacyPolicyState extends State<PrivacyPolicy> {
  late final WebViewController controller;
  bool isLoading = true;

  @override
  void initState() {
    if (!kIsWeb) {
      super.initState();
      controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(ColorConsts.kBackgroundColor)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (String url) {
              setState(() {
                isLoading = true;
              });
            },
            onPageFinished: (String url) {
              setState(() {
                isLoading = false;
              });
            },
            onWebResourceError: (WebResourceError error) {},
            onNavigationRequest: (NavigationRequest request) {
              return NavigationDecision.navigate;
            },
          ),
        )
        ..loadRequest(Uri.parse('https://nyoko.com/privacy-policy'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return kIsWeb
        ? PrivacyPolicyScreenWidget(
            isLoggedIn: true,
          )
        : Scaffold(
            appBar: AppBar(
              leading: backButton(context),
            ),
            body: Stack(
              children: [
                WebViewWidget(
                  controller: controller,
                  layoutDirection: TextDirection.ltr,
                ),
                if (isLoading)
                  const Center(
                    child: CircularProgressIndicator(),
                  ),
              ],
            ),
          );
  }
}

class PrivacyPolicyScreenWidget extends StatefulWidget {
  PrivacyPolicyScreenWidget({
    super.key,
    this.isLoggedIn = false,
  });
  bool isLoggedIn;

  @override
  State<PrivacyPolicyScreenWidget> createState() =>
      _PrivacyPolicyScreenWidgetState();
}

class _PrivacyPolicyScreenWidgetState extends State<PrivacyPolicyScreenWidget> {
  GlobalKey section1 = GlobalKey();

  GlobalKey section2 = GlobalKey();

  GlobalKey section3 = GlobalKey();

  GlobalKey section4 = GlobalKey();

  GlobalKey section5 = GlobalKey();

  GlobalKey section6 = GlobalKey();

  GlobalKey section7 = GlobalKey();

  GlobalKey section8 = GlobalKey();

  GlobalKey section9 = GlobalKey();

  GlobalKey section10 = GlobalKey();

  GlobalKey section11 = GlobalKey();

  GlobalKey section12 = GlobalKey();

  GlobalKey section13 = GlobalKey();

  final yourScrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return privacyPolicyWidget(true);
      } else {
        return privacyPolicyWidget(false);
      }
    });
  }

  Widget privacyPolicyWidget(isWeb) {
    return Scaffold(
        appBar: isWeb
            ? MyAppBar(
                isLoggedIn: widget.isLoggedIn,
              )
            : AppBar(
                leading: backButton(context),
              ),
        backgroundColor: Colors.black,
        body: ScrollbarTheme(
            data: ScrollbarThemeData(
              thumbColor: WidgetStateProperty.all(ColorConsts.kBackgroundColor),
              radius: const Radius.circular(20),
            ),
            child: RawScrollbar(
              thumbColor: ColorConsts.kCardsColor,
              radius: const Radius.circular(20),
              thumbVisibility: true,
              controller: yourScrollController,
              thickness: 10,
              trackVisibility: true,
              child: SingleChildScrollView(
                controller: yourScrollController,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal:
                          AlignmentConstants.getHorizontalPaddingWeb(context)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        height: 20,
                      ),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 14,
                            color: Colors.white,
                          ),
                          children: [
                            TextSpan(
                              text: "PRIVACY POLICY\n\n",
                              style: TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            TextSpan(
                              text: "Last updated ",
                              style: TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(
                              text: "April 01, 2023\n\n",
                              style: TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(
                              text:
                                  "This privacy notice for Nyoko Inc (doing business as Nyoko) (",
                            ),
                            TextSpan(
                              text: '"Nyoko", ',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: '"'),
                            TextSpan(
                              text: 'we',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: '", "'),
                            TextSpan(
                              text: 'us',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: '", or "'),
                            TextSpan(
                              text: 'our',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: '"),'),
                            TextSpan(
                              text:
                                  " describes how and why we might collect, store, use, and/or share (",
                            ),
                            TextSpan(
                              text: '"process"',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(
                              text:
                                  ") your information when you use our services (",
                            ),
                            TextSpan(
                              text: '"Services"',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(
                              text: "), such as when you:\n",
                            ),
                          ],
                        ),
                      ),
                      buildBulletPoint(
                          "Visit our website at https://nyoko.com, or any website of ours that links to this privacy notice"),
                      buildBulletPoint(
                          "Download and use our mobile application Nyoko, or any other application of ours that links to this privacy notice"),
                      buildBulletPoint(
                          "Engage with us in other related ways, including any sales, marketing, or events"),
                      SizedBox(height: 10),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 14,
                            color: Colors.white,
                            height: 1.5,
                          ),
                          children: [
                            TextSpan(
                              text: "Questions or concerns? ",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(
                              text:
                                  "Reading this privacy notice will help you understand your privacy rights and choices. If you do not agree with our policies and practices, please do not use our Services. If you still have any questions or concerns, please contact us at ",
                            ),
                            TextSpan(
                              text: "contact@nyoko.com.",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "SUMMARY OF KEY POINTS",
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                          'This summary provides key points from our privacy notice, but you can find out more details about any of these topics by clicking the link following each key point or by using our table of contents below to find the section you are looking for.',
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w200,
                            fontSize: 14,
                            color: Colors.white,
                          )),
                      questionAndAnswer(
                        'What personal information do we process?',
                        'When you visit, use, or navigate our Services, we may process personal information depending on how you interact with Nyoko and the Services, the choices you make, and the products and features you use. Learn more about personal information you disclose to us',
                      ),
                      questionAndAnswer(
                        'Do we process any sensitive personal information?',
                        'We do not process sensitive personal information.',
                      ),
                      questionAndAnswer(
                        'Do we receive any information from third parties?',
                        'We do not receive any information from third parties.',
                      ),
                      questionAndAnswer(
                        'How do we process your information?',
                        'We process your information to provide, improve, and administer our Services, communicate with you, for security and fraud prevention, and to comply with law. We may also process your information for other purposes with your consent. We process your information only when we have a valid legal reason to do so. Learn more about how we process your information',
                      ),
                      questionAndAnswer(
                        'In what situations and with which parties do we share personal information?',
                        'We may share information in specific situations and with specific third parties. Learn more about when and with whom we share your personal information.',
                      ),
                      questionAndAnswer(
                        'How do we keep your information safe?',
                        'We have organizational and technical processes and procedures in place to protect your personal information. However, no electronic transmission over the internet or information storage technology can be guaranteed to be 100% secure, so we cannot promise or guarantee that hackers, cybercriminals, or other unauthorized third parties will not be able to defeat our security and improperly collect, access, steal, or modify your information. Learn more about how we keep your information safe',
                      ),
                      questionAndAnswer("What are your rights?",
                          "Depending on where you are located geographically, you may have certain rights regarding your personal information. Learn more about your privacy rights"),
                      questionAndAnswer("How do you exercise your rights?",
                          "The easiest way is by visiting  support@nyoko.com , or by contacting us."),
                      questionAndAnswer(
                          "Want to learn more about what Nyoko does with any information we collect? ",
                          "Review the privacy notice in full."),
                      const Text(
                        "TABLE OF CONTENTS",
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      _buildLink("1. WHAT INFORMATION DO WE COLLECT?",
                          'infocollect', 1),
                      _buildLink("2. HOW DO WE PROCESS YOUR INFORMATION?",
                          'infouse', 2),
                      _buildLink(
                          "3. WHEN AND WITH WHOM DO WE SHARE YOUR PERSONAL INFORMATION?",
                          'whoshare',
                          3),
                      _buildLink("4. DO WE USE COOKIES TRACKING TECHNOLOGIES?",
                          'cookies', 4),
                      _buildLink("5. HOW LONG DO WE KEEP YOUR INFORMATION?",
                          'inforetain', 5),
                      _buildLink("6. HOW DO WE KEEP YOUR INFORMATION SAFE?",
                          'infosafe', 6),
                      _buildLink("7. DO WE COLLECT INFORMATION FROM MINORS?",
                          'infominors', 7),
                      _buildLink("8. WHAT ARE YOUR PRIVACY RIGHTS?",
                          'privacyrights', 8),
                      _buildLink(
                          "9. CONTROLS FOR DO-NOT-TRACK FEATURES", 'DNT', 9),
                      _buildLink(
                          "10. DO CALIFORNIA RESIDENTS HAVE SPECIFIC PRIVACY RIGHTS?",
                          'caresidents',
                          10),
                      _buildLink("11. DO WE MAKE UPDATES TO THIS NOTICE?",
                          'policyupdates', 11),
                      _buildLink(
                          "12. HOW CAN YOU CONTACT US ABOUT THIS NOTICE?",
                          'contact',
                          12),
                      _buildLink(
                          "13. HOW CAN YOU REVIEW, UPDATE, OR DELETE THE DATA WE COLLECT FROM YOU?",
                          'request',
                          13),
                      const SizedBox(
                        height: 20,
                      ),
                      section1Widget(),
                      const SizedBox(
                        height: 20,
                      ),
                      section2Widget(),
                      const SizedBox(
                        height: 20,
                      ),
                      section3Widget(),
                      const SizedBox(
                        height: 20,
                      ),
                      section4Widget(),
                      // const SizedBox(
                      //   height: 20,
                      // ),
                      section5Widget(),
                      const SizedBox(
                        height: 20,
                      ),
                      section6Widget(),
                      const SizedBox(
                        height: 20,
                      ),
                      section7Widget(),
                      const SizedBox(
                        height: 20,
                      ),
                      section8Widget(),
                      const SizedBox(
                        height: 20,
                      ),
                      section9Widget(),
                      const SizedBox(
                        height: 20,
                      ),
                      section10Widget(),
                      const SizedBox(
                        height: 20,
                      ),
                      section11Widget(),
                      const SizedBox(
                        height: 20,
                      ),
                      section12Widget(),
                      const SizedBox(
                        height: 20,
                      ),
                      section13Widget(),
                    ],
                  ),
                ),
              ),
            )));
  }

  Widget _buildListItem(String item) {
    return Container(
      padding: const EdgeInsets.only(top: 2.0, bottom: 2, left: 30),
      child: Row(
        children: [
          const Text('-  '),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.7,
            child: Text(item,
                style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          ),
        ],
      ),
    );
  }

  Widget _buildLink(String text, String section, int index) {
    return InkWell(
      onTap: () {
        if (index == 1) {
          Scrollable.ensureVisible(
            section1.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 2) {
          Scrollable.ensureVisible(
            section2.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 3) {
          Scrollable.ensureVisible(
            section3.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 4) {
          Scrollable.ensureVisible(
            section4.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 5) {
          Scrollable.ensureVisible(
            section5.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 6) {
          Scrollable.ensureVisible(
            section6.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 7) {
          Scrollable.ensureVisible(
            section7.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 8) {
          Scrollable.ensureVisible(
            section8.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 9) {
          Scrollable.ensureVisible(
            section9.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 10) {
          Scrollable.ensureVisible(
            section10.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 11) {
          Scrollable.ensureVisible(
            section11.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 12) {
          Scrollable.ensureVisible(
            section12.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 13) {
          Scrollable.ensureVisible(
            section13.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.0),
        child: Text(
          text,
          style: const TextStyle(
            color: ColorConsts.kHeadingsAndLogosColor,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  // Helper method to create bullet points

  Widget section8Widget() {
    return Container(
        key: section8,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('8. WHAT ARE YOUR PRIVACY RIGHTS?',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          RichText(
            text: const TextSpan(
              text: "In Short: ",
              style: TextStyle(
                fontFamily: kFontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.white,
                fontStyle: FontStyle.italic,
              ),
              children: [
                TextSpan(
                  text:
                      " You may review, change, or terminate your account at any time.",
                  style: TextStyle(fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          RichText(
              text: TextSpan(
                  style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor),
                  children: [
                const TextSpan(
                  text:
                      'If you are located in the EEA or UK and you believe we are unlawfully processing your personal information, you also have the right to complain to your ',
                ),
                TextSpan(
                  text: ' Member State data protection authority ',
                  style: const TextStyle(
                    color: Color(0xFF3030F1), // RGB(48, 48, 241)
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      js.WebFunctions().open(
                          "https://ec.europa.eu/newsroom/article29/items/612080");
                    },
                ),
                const TextSpan(
                  text: 'or UK data protection authority.',
                ),
              ])),
          const SizedBox(height: 20),
          RichText(
              text: TextSpan(
                  style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor),
                  children: [
                const TextSpan(
                  text:
                      'If you are located in Switzerland, you may contact the ',
                ),
                TextSpan(
                  text:
                      ' Federal Data Protection and Information Commissioner.',
                  style: const TextStyle(
                    color: Color(0xFF3030F1), // RGB(48, 48, 241)
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      js.WebFunctions().open(
                          "https://www.edoeb.admin.ch/edoeb/en/home.html");
                    },
                ),
              ])),
          const SizedBox(height: 20),
          bulletPointText("Withdrawing your consent:",
              ' If we are relying on your consent to process your personal information, which may be express and/or implied consent depending on the applicable law, you have the right to withdraw your consent at any time. You can withdraw your consent at any time by contacting us by using the contact details provided in the section "HOW CAN YOU CONTACT US ABOUT THIS NOTICE?" below.'),
          const SizedBox(height: 20),
          Text(
              "However, please note that this will not affect the lawfulness of the processing before its withdrawal nor, when applicable law allows, will it affect the processing of your personal information conducted in reliance on lawful processing grounds other than consent.",
              style: WebStyles.h8(
                ColorConsts.kHeadingsAndLogosColor,
              )),
          const SizedBox(height: 20),
          bulletPointText(
              "Opting out of marketing and promotional communications:",
              ' You can unsubscribe from our marketing and promotional communications at any time by replying "STOP" or "UNSUBSCRIBE" to the SMS messages that we send, or by contacting us using the details provided in the section "HOW CAN YOU CONTACT US ABOUT THIS NOTICE?" below. You will then be removed from the marketing lists. However, we may still communicate with you — for example, to send you service-related messages that are necessary for the administration and use of your account, to respond to service requests, or for other non-marketing purposes.'),
          bulletPointText("Account Information",
              "If you would at any time like to review or change the information in your account or terminate your account, you can:"),
          _buildListItem(
            "Log in to your account settings and update your user account.",
          ),
          _buildListItem("Contact us using the contact information provided."),
          _buildListItem(
              "You have the option to delete your account on your own terms by visiting the settings section of the app. Upon your request to delete your account, your account and information from our active databases will be removed. However, we may retain some information in our files to prevent fraud, troubleshoot problems, assist with any investigations, enforce our legal terms and/or comply with applicable legal requirements."),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(" •  "),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      text: "Cookies and similar technologies: ",
                      style:
                          WebStyles.h8Bold(ColorConsts.kHeadingsAndLogosColor),
                      children: [
                        const TextSpan(
                            text:
                                ' Most Web browsers are set to accept cookies by default. If you prefer, you can usually choose to set your browser to remove cookies and to reject cookies. If you choose to remove cookies or reject cookies, this could affect certain features or services of our Services. You may also '),
                        TextSpan(
                          text:
                              ' opt out of interest-based advertising by advertisers ',
                          style: const TextStyle(
                            color: Color(0xFF3030F1), // RGB(48, 48, 241)
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              js.WebFunctions().open(
                                  "https://optout.aboutads.info/?c=2&lang=EN");
                            },
                        ),
                        const TextSpan(
                          text: ' on our Services.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(
              "If you have questions or comments about your privacy rights, you may email us at support@nyoko.com.",
              style: WebStyles.h8(
                ColorConsts.kHeadingsAndLogosColor,
              ))
        ]));
  }

  Widget section13Widget() {
    return Container(
        key: section13,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
              '13. HOW CAN YOU REVIEW, UPDATE, OR DELETE THE DATA WE COLLECT FROM YOU?',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          Text(
              "Based on the applicable laws of your country, you may have the right to request access to the personal information we collect from you, change that information, or delete it. To do so, you can visit the settings section of the app where you'll find options to delete your account either temporarily or permanently. If you have any questions or need further assistance, you can also contact us at support@nyoko.com.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          const SizedBox(height: 20),
          const SizedBox(height: 20),
        ]));
  }

  Widget section12Widget() {
    return Container(
        key: section12,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('12. HOW CAN YOU CONTACT US ABOUT THIS NOTICE?',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          Text(
              'If you have questions or comments about this notice, you may email us at support@nyoko.com or by post to:',
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          _buildListItem("Nyoko Inc"),
          _buildListItem("Doha, Qatar"),
          _buildListItem("Doha, Qatar"),
          _buildListItem("Qatar"),
        ]));
  }

  Widget section11Widget() {
    return Container(
        key: section11,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('11. DO WE MAKE UPDATES TO THIS NOTICE?',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          RichText(
            text: const TextSpan(
              text: "In Short: ",
              style: TextStyle(
                fontFamily: kFontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.white,
                fontStyle: FontStyle.italic,
              ),
              children: [
                TextSpan(
                  text:
                      "Yes, we will update this notice as necessary to stay compliant with relevant laws.",
                  style: TextStyle(fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
              'We may update this privacy notice from time to time. The updated version will be indicated by an updated "Revised" date and the updated version will be effective as soon as it is accessible. If we make material changes to this privacy notice, we may notify you either by prominently posting a notice of such changes or by directly sending you a notification. We encourage you to review this privacy notice frequently to be informed of how we are protecting your information.',
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section10Widget() {
    return Container(
        key: section10,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('10. DO CALIFORNIA RESIDENTS HAVE SPECIFIC PRIVACY RIGHTS?',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          RichText(
            text: const TextSpan(
              text: "In Short: ",
              style: TextStyle(
                fontFamily: kFontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.white,
                fontStyle: FontStyle.italic,
              ),
              children: [
                TextSpan(
                  text:
                      " Yes, if you are a resident of California, you are granted specific rights regarding access to your personal information.",
                  style: TextStyle(fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
              'California Civil Code Section 1798.83, also known as the "Shine The Light" law, permits our users who are California residents to request and obtain from us, once a year and free of charge, information about categories of personal information (if any) we disclosed to third parties for direct marketing purposes and the names and addresses of all third parties with which we shared personal information in the immediately preceding calendar year. If you are a California resident and would like to make such a request, please submit your request in writing to us using the contact information provided below.',
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          Text(
              "If you are under 18 years of age, reside in California, and have a registered account with Services, you have the right to request removal of unwanted data that you publicly post on the Services. To request removal of such data, please contact us using the contact information provided below and include the email address associated with your account and a statement that you reside in California. We will make sure the data is not publicly displayed on the Services, but please be aware that the data may not be completely or comprehensively removed from all our systems (e.g., backups, etc.).",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section9Widget() {
    return Container(
        key: section9,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('9. CONTROLS FOR DO-NOT-TRACK FEATURES',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          Text(
              'Most web browsers and some mobile operating systems and mobile applications include a Do-Not-Track ("DNT") feature or setting you can activate to signal your privacy preference not to have data about your online browsing activities monitored and collected. At this stage no uniform technology standard for recognizing and implementing DNT signals has been finalized. As such, we do not currently respond to DNT browser signals or any other mechanism that automatically communicates your choice not to be tracked online. If a standard for online tracking is adopted that we must follow in the future, we will inform you about that practice in a revised version of this privacy notice.',
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section7Widget() {
    return Container(
        key: section7,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('7. DO WE COLLECT INFORMATION FROM MINORS?',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          RichText(
            text: const TextSpan(
              text: "In Short: ",
              style: TextStyle(
                fontFamily: kFontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.white,
                fontStyle: FontStyle.italic,
              ),
              children: [
                TextSpan(
                  text:
                      " We do not knowingly collect data from or market to children under 18 years of age.",
                  style: TextStyle(fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
              "We do not knowingly solicit data from or market to children under 18 years of age. By using the Services, you represent that you are at least 18. If we learn that personal information from users less than 18 years of age has been collected, we will deactivate the account and take reasonable measures to promptly delete such data from our records. If you become aware of any data we may have collected from children under age 18, please contact us at support@nyoko.com.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section6Widget() {
    return Container(
        key: section6,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('6. HOW DO WE KEEP YOUR INFORMATION SAFE?',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          RichText(
            text: const TextSpan(
              text: "In Short: ",
              style: TextStyle(
                fontFamily: kFontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.white,
                fontStyle: FontStyle.italic,
              ),
              children: [
                TextSpan(
                  text:
                      " We aim to protect your personal information through a system of organizational and technical security measures.",
                  style: TextStyle(fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
              "We have implemented appropriate and reasonable technical and organizational security measures designed to protect the security of any personal information we process. However, despite our safeguards and efforts to secure your information, no electronic transmission over the Internet or information storage technology can be guaranteed to be 100% secure, so we cannot promise or guarantee that hackers, cybercriminals, or other unauthorized third parties will not be able to defeat our security and improperly collect, access, steal, or modify your information. Although we will do our best to protect your personal information, transmission of personal information to and from our Services is at your own risk. You should only access the Services within a secure environment.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section5Widget() {
    return Container(
        key: section5,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('5. HOW LONG DO WE KEEP YOUR INFORMATION?',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          RichText(
            text: const TextSpan(
              text: "In Short: ",
              style: TextStyle(
                fontFamily: kFontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.white,
                fontStyle: FontStyle.italic,
              ),
              children: [
                TextSpan(
                  text:
                      "  We keep your information for as long as necessary to fulfill the purposes outlined in this privacy notice unless otherwise required by law.",
                  style: TextStyle(fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
              "We will only keep your personal information for as long as it is necessary for the purposes set out in this privacy notice, unless a longer retention period is required or permitted by law (such as tax, accounting, or other legal requirements). No purpose in this notice will require us keeping your personal information for longer than two (2) months past the termination of the user's account.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          Text(
              "When we have no ongoing legitimate business need to process your personal information, we will either delete or anonymize such information, or, if this is not possible (for example, because your personal information has been stored in backup archives), then we will securely store your personal information and isolate it from any further processing until deletion is possible.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
        ]));
  }

  Widget section4Widget() {
    return Container(
        key: section4,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('4. DO WE USE COOKIES AND OTHER TRACKING TECHNOLOGIES?',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          RichText(
            text: const TextSpan(
              text: "In Short: ",
              style: TextStyle(
                fontFamily: kFontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.white,
                fontStyle: FontStyle.italic,
              ),
              children: [
                TextSpan(
                  text:
                      "  We may use cookies tracking technologies to collect and store your information.",
                  style: TextStyle(fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
              "We may use cookies and similar tracking technologies (like web beacons and pixels) to access or store information. Specific information about how we use such technologies and how you can refuse certain cookies is set out in our Cookie Notice.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section2Widget() {
    return Container(
      key: section2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('2. HOW DO WE PROCESS YOUR INFORMATION?',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          RichText(
            text: const TextSpan(
              text: "In Short: ",
              style: TextStyle(
                fontFamily: kFontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.white,
                fontStyle: FontStyle.italic,
              ),
              children: [
                TextSpan(
                  text:
                      " We process your information to provide, improve, and administer our Services, communicate with you, for security and fraud prevention, and to comply with law. We may also process your information for other purposes with your consent.",
                  style: TextStyle(fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
              "We process your personal information for a variety of reasons, depending on how you interact with our Services, including:",
              style: WebStyles.h8Bold(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          bulletPointText(
            'To facilitate account creation and authentication and otherwise manage user accounts.',
            'We may process your information so you can create and log in to your account, as well as keep your account in working order.',
          ),
          bulletPointText(
            'To deliver and facilitate delivery of services to the user.',
            'We may process your information to provide you with the requested service.',
          ),
          bulletPointText(
            'To respond to user inquiries/offer support to users.',
            'We may process your information to respond to your inquiries and solve any potential issues you might have with the requested service.',
          ),
          bulletPointText(
            'To fulfill and manage your orders.',
            'We may process your information to fulfill and manage your orders, payments, returns, and exchanges made through the Services.',
          ),
          bulletPointText(
            'To enable user-to-user communications.',
            'We may process your information if you choose to use any of our offerings that allow for communication with another user.',
          ),
          bulletPointText(
              "To evaluate and improve our Services, products, marketing, and your experience.",
              "We may process your information when we believe it is necessary to identify usage trends, determine the effectiveness of our promotional campaigns, and to evaluate and improve our Services, products, marketing, and your experience."),
          bulletPointText("To identify usage trends.",
              "We may process information about how you use our Services to better understand how they are being used so we can improve them.")
        ],
      ),
    );
  }

  Widget section3Widget() {
    return Container(
      key: section3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('3. WHEN AND WITH WHOM DO WE SHARE YOUR PERSONAL INFORMATION?',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          RichText(
            text: const TextSpan(
              text: "In Short: ",
              style: TextStyle(
                fontFamily: kFontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.white,
                fontStyle: FontStyle.italic,
              ),
              children: [
                TextSpan(
                  text:
                      " We may share information in specific situations described in this section and/or with the following third parties.",
                  style: TextStyle(fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
              "We may need to share your personal information in the following situations:",
              style: WebStyles.h8Bold(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
          bulletPointText(
            "Business Transfers.",
            " We may share or transfer your information in connection with, or during negotiations of, any merger, sale of company assets, financing, or acquisition of all or a portion of our business to another company.",
          ),
          bulletPointText(
            "When we use Google Maps Platform APIs.",
            " We may share your information with certain Google Maps Platform APIs (e.g., Google Maps API, Places API). We obtain and store on your device ('cache') your location for one (1) month. You may revoke your consent anytime by contacting us.",
          ),
          bulletPointText(
            "Affiliates.",
            " We may share your information with our affiliates, in which case we will require those affiliates to honor this privacy notice.",
          ),
          bulletPointText(
            "Other Users.",
            " When you share personal information (for example, by posting comments, contributions, or other content to the Services) or otherwise interact with public areas of the Services, such personal information may be viewed by all users and may be publicly made available outside the Services in perpetuity.",
          ),
          bulletPointText(
            "Offer Wall.",
            " Our application(s) may display a third-party hosted 'offer wall'. Such an offer wall allows third-party advertisers to offer virtual currency, gifts, or other items to users in return for the acceptance and completion of an advertisement offer.",
          ),
        ],
      ),
    );
  }

  Widget section1Widget() {
    return Container(
        key: section1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('1. WHAT INFORMATION DO WE COLLECT?',
                style: WebStyles.h6Bold(
                    color: ColorConsts.kHeadingsAndLogosColor)),
            const SizedBox(height: 20),
            Text('Personal information you disclose to us',
                style: WebStyles.h8Bold(ColorConsts.kHeadingsAndLogosColor)),
            const SizedBox(height: 20),
            const Text(
                'In Short: We collect personal information that you provide to us.',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  color: Colors.white,
                )),
            const SizedBox(height: 20),
            Text(
                'We collect personal information that you voluntarily provide to us when you register on the Services, express an interest in obtaining information about us or our products and Services, when you participate in activities on the Services, or otherwise when you contact us.',
                style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
            const SizedBox(height: 20),
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontFamily: kFontFamily,
                  fontSize: 14,
                  color: Colors.white,
                ),
                children: [
                  TextSpan(
                    text: "Personal Information Provided by You: ",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text:
                        ' The personal information that we collect depends on the context of your interactions with us and the Services, the choices you make, and the products and features you use. The personal information we collect may include the following:',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _buildListItem('Names'),
            _buildListItem('Phone Number'),
            _buildListItem('Email address'),
            _buildListItem('Job titles'),
            _buildListItem('Username'),
            _buildListItem('Username'),
            _buildListItem('Passwords'),
            _buildListItem('Identification'),
            _buildListItem('Date of Birth'),
            _buildListItem('Clearance Certificate'),
            _buildListItem('Address'),
            const SizedBox(height: 20),
            RichText(
              text: TextSpan(
                style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor),
                children: const [
                  TextSpan(
                    text: "Sensitive Information:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: ' We do not process sensitive information.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            RichText(
              text: TextSpan(
                style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor),
                children: const [
                  TextSpan(
                    text: "Application Data:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text:
                        ' If you use our application(s), we also may collect the following information if you choose to provide us with access or permission:',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            bulletPointText("Geolocation Information.",
                "We may request access or permission to track location-based information from your mobile device, either continuously or while you are using our mobile application(s), to provide certain location-based services. If you wish to change our access or permissions, you may do so in your device's settings."),
            bulletPointText("Mobile Device Access.",
                "We may request access or permission to certain features from your mobile device, including your mobile device's camera, storage, calendar, contacts, and other features. If you wish to change our access or permissions, you may do so in your device's settings."),
            bulletPointText("Mobile Device Data.",
                "We automatically collect device information (such as your mobile device ID, model, and manufacturer), operating system, version information, and system configuration information, device and application identification numbers, browser type and version, Internet service provider and/or mobile carrier."),
            bulletPointText("Push Notifications.",
                "We may request to send you push notifications regarding your account or certain features of the application(s). If you wish to opt out from receiving these types of communications, you may turn them off in your device's settings."),
            const SizedBox(height: 10),
            Text(
                "This information is primarily needed to maintain the security and operation of our application(s), for troubleshooting, and for our internal analytics and reporting purposes.",
                style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
            const SizedBox(height: 10),
            Text(
                "All personal information that you provide to us must be true, complete, and accurate, and you must notify us of any changes to such personal information.",
                style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
            const SizedBox(height: 20),
            Text(
              "Information automatically collected",
              style: WebStyles.h8Bold(ColorConsts.kHeadingsAndLogosColor),
            ),
            const SizedBox(height: 10),
            RichText(
              text: const TextSpan(
                text: "In Short: ",
                style: TextStyle(
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.white,
                  fontStyle: FontStyle.italic,
                ),
                children: [
                  TextSpan(
                    text:
                        "Some information — such as your Internet Protocol (IP) address and/or browser and device characteristics — is collected automatically when you visit our Services.",
                    style: TextStyle(fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            Text(
              "We automatically collect certain information when you visit, use, or navigate the Services. This information does not reveal your specific identity (like your name or contact information) but may include device and usage information, such as your IP address, browser and device characteristics, operating system, language preferences, referring URLs, device name, country, location, information about how and when you use our Services, and other technical information. This information is primarily needed to maintain the security and operation of our Services, and for our internal analytics and reporting purposes.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor),
            ),
            const SizedBox(
              height: 10,
            ),
            Text(
              "Like many businesses, we also collect information through cookies and similar technologies.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor),
            ),
            const SizedBox(
              height: 10,
            ),
            Text(
              "The information we collect includes:",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor),
            ),
            const SizedBox(height: 10),
            bulletPointText(
              "Log and Usage Data",
              "This includes service-related, diagnostic, usage, and performance information such as your IP address, device information, browser type, and details about your activity.",
            ),
            bulletPointText(
              "Device Data",
              "We collect information about the device you're using such as IP address, device identification numbers, location, browser type, and more.",
            ),
            bulletPointText(
              "Location Data",
              "We collect data about your device's location, which could be either precise or imprecise depending on your device's settings. You can opt-out by disabling location services on your device.",
            )
          ],
        ));
  }
}

Widget questionAndAnswer(String s1, String s2) {
  return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s1, style: WebStyles.h7bold()),
          const SizedBox(
            height: 5,
          ),
          Text(s2, style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
        ],
      ));
}

Widget buildBulletPoint(String text) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('• '),
        Expanded(
          child: Text(
            '$text',
            style: const TextStyle(
              fontFamily: 'Lato',
              fontSize: 14,
              color: Colors.white,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget bulletPointText(String title, String description) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(" •  "),
        Expanded(
          child: RichText(
            text: TextSpan(
              text: "$title ",
              style: WebStyles.h8Bold(ColorConsts.kHeadingsAndLogosColor),
              children: [
                TextSpan(
                  text: description,
                  style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
