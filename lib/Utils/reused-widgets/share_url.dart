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
        padding: const EdgeInsets.only(right: 5),
        child: SvgPicture.asset('assets/icons/upload.svg',
            height: 26,
            fit: BoxFit.fitWidth,
            allowDrawingOutsideViewBox: true,
            colorFilter: const ColorFilter.mode(
                ColorConsts.kHeadingsAndLogosColor, BlendMode.srcATop)),
      ),
    );

    //  SingleChildScrollView(
    //       padding: const EdgeInsets.all(24),
    //       child: Column(
    //         crossAxisAlignment: CrossAxisAlignment.start,
    //         mainAxisSize: MainAxisSize.min,
    //         children: <Widget>[
    //           const SizedBox(height: 16),
    //           TextField(
    //             decoration: const InputDecoration(
    //               border: OutlineInputBorder(),
    //               labelText: 'Share uri',
    //               hintText: 'Enter the uri you want to share',
    //             ),
    //             maxLines: null,
    //             onChanged: (String value) {
    //               setState(() => uri = value);
    //             },
    //           ),
    //           const SizedBox(height: 16),

    //           const SizedBox(height: 16),
    //           Builder(
    //             builder: (BuildContext context) {
    //               return ElevatedButton(
    //                 style: ElevatedButton.styleFrom(
    //                   foregroundColor: Theme.of(context).colorScheme.onPrimary,
    //                   backgroundColor: Theme.of(context).colorScheme.primary,
    //                 ),
    //                 onPressed:  () => _onShareWithResult(context),
    //                 child: const Text('Share'),
    //               );
    //             },
    //           ),
    //           const SizedBox(height: 16),
    //           ],
    //       ),
    // );
  }

  void _onShareWithResult(BuildContext context) async {
    // A builder is used to retrieve the context immediately
    // surrounding the ElevatedButton.
    //
    // The context's `findRenderObject` returns the first
    // RenderObject in its descendent tree when it's not
    // a RenderObjectWidget. The ElevatedButton's RenderObject
    // has its position and size after it's built.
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
