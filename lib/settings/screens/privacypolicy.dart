import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PrivacyPolicy extends StatefulWidget {
  const PrivacyPolicy({super.key});

  @override
  State<PrivacyPolicy> createState() => _PrivacyPolicyState();
}

class _PrivacyPolicyState extends State<PrivacyPolicy> {
  late final WebViewController controller;
  bool isLoading = true;
  GlobalKey section1 = GlobalKey();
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
        ? Scaffold(
            appBar: MyAppBar(),
            backgroundColor: Colors.black,
            body: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.of(context).size.width * 0.05),
                child: SingleChildScrollView(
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
                      _buildBulletPoint(
                          "Visit our website at https://nyoko.com, or any website of ours that links to this privacy notice"),
                      _buildBulletPoint(
                          "Download and use our mobile application Nyoko, or any other application of ours that links to this privacy notice"),
                      _buildBulletPoint(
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
                      Container(
                        key: section1,
                        child: Text('1. WHAT INFORMATION DO WE COLLECT?',
                            style: WebStyles.h6Bold(
                                color: ColorConsts.kHeadingsAndLogosColor)),
                      ),
                      const SizedBox(height: 20),
                      Text('Personal information you disclose to us',
                          style: WebStyles.h8Bold(
                              ColorConsts.kHeadingsAndLogosColor)),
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
                          style:
                              WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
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
                              text: "Personal Information Provided by You. ",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(
                              text:
                                  '    The personal information that we collect depends on the context of your interactions with us and the Services, the choices you make, and the products and features you use. The personal information we collect may include the following:',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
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
                      RichText(
                        text: TextSpan(
                          style:
                              WebStyles.h8(ColorConsts.kHeadingsAndLogosColor),
                          children: const [
                            TextSpan(
                              text: "Sensitive Information.",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(
                              text: ' We do not process sensitive information.',
                            ),
                          ],
                        ),
                      ),
                      RichText(
                        text: TextSpan(
                          style:
                              WebStyles.h8(ColorConsts.kHeadingsAndLogosColor),
                          children: const [
                            TextSpan(
                              text: "Application Data.",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(
                              text:
                                  ' If you use our application(s), we also may collect the following information if you choose to provide us with access or permission:',
                            ),
                          ],
                        ),
                      ),
                      bulletPointText("Geolocation Information.",
                          "We may request access or permission to track location-based information from your mobile device, either continuously or while you are using our mobile application(s), to provide certain location-based services. If you wish to change our access or permissions, you may do so in your device's settings."),
                      bulletPointText("Mobile Device Access.",
                          "We may request access or permission to certain features from your mobile device, including your mobile device's camera, storage, calendar, contacts, and other features. If you wish to change our access or permissions, you may do so in your device's settings."),
                      bulletPointText("Mobile Device Data.",
                          "We automatically collect device information (such as your mobile device ID, model, and manufacturer), operating system, version information, and system configuration information, device and application identification numbers, browser type and version, Internet service provider and/or mobile carrier."),
                      bulletPointText("Push Notifications.",
                          "We may request to send you push notifications regarding your account or certain features of the application(s). If you wish to opt out from receiving these types of communications, you may turn them off in your device's settings."),
                      SizedBox(height: 20),
                      Text(
                        "This information is primarily needed to maintain the security and operation of our application(s), for troubleshooting, and for our internal analytics and reporting purposes.",
                        style: TextStyle(height: 1.5),
                      ),
                      SizedBox(height: 16),
                      Text(
                        "All personal information that you provide to us must be true, complete, and accurate, and you must notify us of any changes to such personal information.",
                        style: TextStyle(height: 1.5),
                      ),
                      SizedBox(height: 16),
                      Text(
                        "Information automatically collected",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      SizedBox(height: 16),
                      RichText(
                        text: TextSpan(
                          text: "In Short: ",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                              fontSize: 16),
                          children: [
                            TextSpan(
                              text:
                                  "Some information — such as your Internet Protocol (IP) address and/or browser and device characteristics — is collected automatically when you visit our Services.",
                              style: TextStyle(
                                fontWeight: FontWeight.normal,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )))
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

  Widget _buildListItem(String item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Text(
        item,
        style: TextStyle(),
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

  Widget questionAndAnswer(String s1, String s2) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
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

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "•  ",
            style: TextStyle(color: Colors.white),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 14,
                  color: Colors.white,
                ),
                children: [
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to create bullet points
  Widget bulletPointText(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("• "),
          Expanded(
            child: RichText(
              text: TextSpan(
                text: "$title ",
                style: WebStyles.h7bold(),
                children: [
                  TextSpan(
                    text: description,
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
