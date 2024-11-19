import 'dart:js' if (dart.library.io) 'package:nyoko/Utils/random.dart' as js;

import 'package:dio/dio.dart';
import 'dart:html' if (dart.library.io) 'package:nyoko/Utils/random.dart'
    as html;

class WebFunctions {
  open(String url) {
    js.context.callMethod('open', [url]);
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
