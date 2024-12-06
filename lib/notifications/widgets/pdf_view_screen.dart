import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

/// Represents HomePagePDF for Navigation
class HomePagePDFPDF extends StatefulWidget {
  HomePagePDFPDF(this.url, {super.key});
  String? url;

  @override
  _HomePagePDF createState() => _HomePagePDF();
}

class _HomePagePDF extends State<HomePagePDFPDF> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SfPdfViewer.network(
        widget.url!,
        key: _pdfViewerKey,
      ),
    );
  }
}
