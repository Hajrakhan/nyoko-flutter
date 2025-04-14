// html_stub.dart
// This file will be used for non-web platforms

import 'dart:ui';

class WebFunctions {
  open(String url) {}
  downloadImagesWeb(bookingid, folderName) async {}
  bool isMobileBrowser() {
    return false;
  }

  openUrl(String url) {
    return null;
  }

  void updateMetaTags(String name, String description, String imageUrl) {}

  bool isAndroidBrowser() {
    return false;
  }

  downloadOneImageWeb(String imageUrl) async {}

  Future<void> downloadOnePDFWeb(String pdfUrl) async {}
  void addSafariFocusOutListener() {}
  Future<void> saveImageFromViewphotos(context, _url) async {}
}

class FocusOutDetector {
  FocusOutDetector({VoidCallback? onFocusOut}) {
    print('IOS function');
  }
  void dispose() {}
}
