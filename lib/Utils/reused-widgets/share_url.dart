import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:share_plus/share_plus.dart';

class ShareUrl extends StatefulWidget {
  ShareUrl({super.key, required this.uri});
  String uri;

  @override
  DemoAppState createState() => DemoAppState();
}

class DemoAppState extends State<ShareUrl> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _onShareWithResult(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1),
        child: SvgPicture.asset(
          'assets/icons/upload.svg',
          height: 26,
          fit: BoxFit.fitWidth,
          allowDrawingOutsideViewBox: true,
        ),
      ),
    );
  }

  void _onShareWithResult(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    ShareResult shareResult;
    shareResult = await Share.shareUri(
      Uri.parse(widget.uri),
      sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
    );
    scaffoldMessenger.showSnackBar(getResultSnackBar(shareResult));
  }

  SnackBar getResultSnackBar(ShareResult result) {
    return SnackBar(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Share result: ${result.status}"),
          if (result.status == ShareResultStatus.success)
            Text("Shared to: ${result.raw}")
        ],
      ),
    );
  }
}
