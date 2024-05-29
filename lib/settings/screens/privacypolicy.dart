import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PrivacyPolicy extends StatelessWidget {
  PrivacyPolicy({super.key});

  final controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(ColorConsts.kBackgroundColor)
    ..setNavigationDelegate(
      NavigationDelegate(
        onWebResourceError: (WebResourceError error) {},
        onNavigationRequest: (NavigationRequest request) {
          return NavigationDecision.navigate;
        },
      ),
    )
    ..loadRequest(Uri.parse(SettingController().privacyPolicyUrl));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: backButton(context),
      ),
      body: WebViewWidget(
        controller: controller,
        layoutDirection: TextDirection.ltr,
      ),
    );
  }
}
