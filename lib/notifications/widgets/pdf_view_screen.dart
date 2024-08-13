import 'dart:async' show Completer, Future;

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';

class PDFViewScreen extends StatelessWidget {
  LatLng? url;

  PDFViewScreen({
    Key? key,
    this.url,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
            // child: SfPdfViewer.network(
            // 'https://cdn.syncfusion.com/content/PDFViewer/flutter-succinctly.pdf')));
            ));
  }
}
