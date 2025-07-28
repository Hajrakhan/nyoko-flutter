import 'dart:convert';
import 'dart:io';

import 'dart:js' as js;
import 'dart:typed_data';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'dart:html' as html;

import 'package:http/http.dart' as http;

class WebFunctions {
  open(String url) {
    js.context.callMethod('open', [url]);
  }

  openUrl(String url) {
    // html.window.location.href = url; // Let Next.js handle it
    return null;
  }

  Future<void> initGapiClient(String accessToken) async {
    js.context.callMethod('gapi', [])['load']('client',
        js.allowInterop(() async {
      await js.context.callMethod('gapi')['client'].callMethod('init', [
        {
          'apiKey': const String.fromEnvironment(
              'GOOGLE_API_KEY'), // OR hardcode for now
          'discoveryDocs': [
            'https://www.googleapis.com/discovery/v1/apis/drive/v3/rest'
          ],
        }
      ]);

      js.context.callMethod('gapi')['client'].callMethod('setToken', [
        {'access_token': accessToken}
      ]);
    }));
  }

  void updatePageTitle(String newTitle) {
    html.document.title = newTitle;
  }

  void updateMetaTags(String? name, String? description, String? imageUrl) {
    // Update title
    updatePageTitle(name ?? '');
    _updateMetaTag('description', description ?? '');

    // Update Open Graph tags
    _updateMetaTag('og:title', name ?? '');
    _updateMetaTag('og:description', description ?? '');
    _updateMetaTag('og:image', imageUrl ?? '');

    // Update Twitter tags
    _updateMetaTag('twitter:title', name ?? '');
    _updateMetaTag('twitter:description', description ?? '');
    _updateMetaTag('twitter:image', imageUrl ?? '');
  }

  void _updateMetaTag(String name, String content) {
    final metaTag = html.document.querySelector('meta[name="$name"]');
    if (metaTag != null) {
      metaTag.setAttribute('content', content);
    } else {
      final newMetaTag = html.MetaElement()
        ..name = name
        ..content = content;
      html.document.head?.append(newMetaTag);
    }
  }

  bool isAndroidBrowser() {
    final userAgent = html.window.navigator.userAgent.toLowerCase();
    return userAgent.contains('android');
  }

  bool isMobileBrowser() {
    final userAgent = html.window.navigator.userAgent.toLowerCase();
    return userAgent.contains('iphone') ||
        // userAgent.contains('android') ||

        userAgent.contains('ipad');
  }

  Future<void> saveImageFromViewphotos(BuildContext context, _url) async {
    String? message;
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      open(_url);
    } catch (e) {
      message = 'An error occurred while saving the image';
    }

    if (message != null) {
      scaffoldMessenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  downloadOneImageWeb(String imageUrl) async {
    try {
      final http.Response r = await http.get(
        Uri.parse(imageUrl),
      );
      print("hehrere");
      final data = r.bodyBytes;
      print(data);

      final base64data = base64Encode(data);
      print(base64data);

      final a = html.AnchorElement(href: 'data:image/jpeg;base64,$base64data');

      a.download = 'download.jpg';

      a.click();
      a.remove();
    } catch (e) {
      print(e);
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
}
