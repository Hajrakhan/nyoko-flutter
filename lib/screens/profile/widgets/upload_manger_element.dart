import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/portfolio_p.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class UploadManagerPhotoElement extends StatefulWidget {
  //id and image url
  final String? url;
  final bool? loading;
  Function() onTap;

  UploadManagerPhotoElement(
      {super.key,
      required this.url,
      required this.loading,
      required this.onTap});

  @override
  State<UploadManagerPhotoElement> createState() => _PortfolioElementState();
}

class _PortfolioElementState extends State<UploadManagerPhotoElement> {
  bool is_selected = false;
  bool is_loading = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onDoubleTap: () => {
        setState(() {
          if (is_selected) {
            is_selected = false;
            is_loading = false;
          }
        })
      },
      child: Stack(
        children: [
          Opacity(
            opacity: is_loading == true ? 0.5 : 1,
            child: Image.file(
              File(widget.url!),
              fit: BoxFit.fill,
              height: 164,
            ),
          ),
        ],
      ),
    );
  }
}
