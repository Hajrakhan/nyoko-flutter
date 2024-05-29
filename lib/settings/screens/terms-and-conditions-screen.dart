import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TermsAndConditions extends StatelessWidget {
  TermsAndConditions({super.key});

  final controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(ColorConsts.kBackgroundColor)
    ..loadRequest(Uri.parse(SettingController().termsAndConditionsUrl));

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
