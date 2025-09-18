import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ExternalLinkScreen extends StatefulWidget {
  final String? url;
  const ExternalLinkScreen(this.url, {super.key});

  @override
  State<ExternalLinkScreen> createState() => _ExternalLinkScreenState();
}

class _ExternalLinkScreenState extends State<ExternalLinkScreen> {
  late WebViewController controller;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(ColorConsts.kBackgroundColor)
      ..setNavigationDelegate(
        NavigationDelegate(
          onWebResourceError: (WebResourceError error) {
            EasyLoading.dismiss(); // Dismiss loading on error
          },
          onPageStarted: (String url) {
            EasyLoading.show(status: 'Loading...');
          },
          onPageFinished: (String url) {
            EasyLoading.dismiss();
          },
          onNavigationRequest: (NavigationRequest request) {
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url!));
  }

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
