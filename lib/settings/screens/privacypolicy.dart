import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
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
                    SizedBox(
                      height: 20,
                    ),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontFamily: 'Helvetica, Arial, sans-serif',
                          fontSize: 14,
                          color: Colors.white,
                          height: 1.5,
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
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(text: '"'),
                          TextSpan(
                            text: 'we',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(text: '", "'),
                          TextSpan(
                            text: 'us',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(text: '", or "'),
                          TextSpan(
                            text: 'our',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(text: '"),'),
                          TextSpan(
                            text:
                                " describes how and why we might collect, store, use, and/or share (",
                          ),
                          TextSpan(
                            text: "process",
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
                            text: "), such as when you:\n\n",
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
                    SizedBox(height: 20),
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontFamily: 'Helvetica, Arial, sans-serif',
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
                    SizedBox(height: 20),
                    Text(
                      "SUMMARY OF KEY POINTS",
                      style: TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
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

Widget _buildBulletPoint(String text) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "•  ",
          style: TextStyle(color: Colors.white),
        ),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                fontFamily: 'Helvetica, Arial, sans-serif',
                fontSize: 14,
                color: Colors.white,
                height: 1.5,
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
