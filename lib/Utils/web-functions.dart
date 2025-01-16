import 'dart:convert';
import 'dart:io';
import 'dart:js' if (dart.library.io) 'package:nyoko/Utils/random.dart' as js;
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'dart:html' if (dart.library.io) 'package:nyoko/Utils/random.dart'
    as html;

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

class WebFunctions {
  open(String url) {
    js.context.callMethod('open', [url]);
  }

  Future<void> _saveImage(BuildContext context, _url) async {
    String? message;
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    try {
      final http.Response response = await http.get(Uri.parse(_url));

      final dir = await getTemporaryDirectory();
      var filename = '${dir.path}/image.png';

      final file = File(filename);
      await file.writeAsBytes(response.bodyBytes);

      final params = SaveFileDialogParams(sourceFilePath: file.path);
      final finalPath = await FlutterFileDialog.saveFile(params: params);

      if (finalPath != null) {
        message = 'Image saved to disk';
      }
    } catch (e) {
      message = 'An error occurred while saving the image';
    }

    if (message != null) {
      scaffoldMessenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> websaveAndLaunchFile(String imageUrl, String fileName) async {
    print('here I am');
  }

  downloadOneImageWeb(String imageUrl, context) async {
    final isIOS = html.window.navigator.userAgent.contains('iPhone') ||
        html.window.navigator.userAgent.contains('iPad') ||
        html.window.navigator.userAgent.contains('android');
    if (isIOS) {
      websaveAndLaunchFile(imageUrl, "download.jpg");
      _saveImage(context, imageUrl);
    } else {
      try {
        final http.Response r = await http.get(
          Uri.parse(imageUrl),
        );

        final data = r.bodyBytes;
        final base64data = base64Encode(data);

        final a =
            html.AnchorElement(href: 'data:image/jpeg;base64,$base64data');

        a.download = 'download.jpg';

        a.click();
        a.remove();
      } catch (e) {
        print(e);
      }
    }
  }

  Future<void> downloadOnePDFWeb(String pdfUrl) async {
    try {
      // Fetch the PDF from the given URL
      final http.Response response = await http.get(Uri.parse(pdfUrl));

      // Get the data as bytes
      final data = response.bodyBytes;

      // Encode the data in base64
      final base64data = base64Encode(data);

      // Create an AnchorElement with the PDF data
      final a =
          html.AnchorElement(href: 'data:application/pdf;base64,$base64data');

      // Set the download attribute for the anchor element
      a.download = 'download.pdf';

      // Trigger the download by clicking the AnchorElement
      a.click();

      // Remove the element afterward
      a.remove();
    } catch (e) {
      print(e);
    }
  }

  downloadImagesWeb(bookingid, folderName) async {
    var dio = Dio();
    var downloadLink =
        folderName!.downloadLink; // Assuming folderName has the downloadLink
    var fileName = '${bookingid.toString()}_${DateTime.now().toString()}.zip';

    // Start download using an HTML anchor element for web
    html.AnchorElement anchorElement = html.AnchorElement(href: downloadLink);
    anchorElement.download = fileName;
    anchorElement.click();

    // If you want to show download progress, Dio can handle that
    DateTime time1 = DateTime.now();
    await dio.download(folderName!.downloadLink!, fileName,
        onReceiveProgress: (rec, total) {
      //show download progress in the UI or console (optional)
      final int progress = ((rec / total) * 100).toInt();

      DateTime time2 = DateTime.now();
      if (time2.difference(time1).inSeconds > 5) {
        time1 = time2;
        // Optionally, update a UI element to show progress
        print('Downloaded $progress% (${rec ~/ 1024}KB / ${total ~/ 1024}KB)');
      }

      if (progress == 100) {
        print('Download complete');
      }
    });
  }
}

class FocusOutDetector {
  final VoidCallback? onFocusOut;

  FocusOutDetector({this.onFocusOut}) {
    html.document.addEventListener('focusout', (html.Event event) {
      if (event.target is html.InputElement) {
        print("Focusout event fired: ${event.target}");
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }

  void dispose() {
    // html.document.removeEventListener('focusout', _handleFocusOut);
  }

  void _handleFocusOut(html.Event event) {
    print("Focusout detected");
    FocusManager.instance.primaryFocus?.unfocus();
    onFocusOut?.call();
  }
}

bool isMobileBrowser() {
  final userAgent = html.window.navigator.userAgent.toLowerCase();
  return userAgent.contains('iphone') ||
      // userAgent.contains('android') ||
      userAgent.contains('ipad');
}
