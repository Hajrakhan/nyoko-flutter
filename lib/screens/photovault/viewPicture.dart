import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'dart:io';
import 'dart:ui';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/Utils/consts/tab_bar_properties.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/providers/upload.dart';
import 'package:nyoko/screens/photovault/viewPicture.dart';
import 'package:nyoko/screens/photovault/widgets/file.dart';
import 'package:nyoko/screens/profile/widgets/p_add_btn.dart';
import 'package:nyoko/screens/profile/widgets/p_upload_btn.dart';
import 'package:nyoko/screens/profile/widgets/portfolio_element.dart';
import 'package:nyoko/screens/profile/widgets/upload_manger_element.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class ViewPictureScreen extends StatefulWidget {
  static const routeName = 'viewPictureScreen';
  final String url;
  final bool? fromFile;
  const ViewPictureScreen({super.key, required this.url, this.fromFile});

  @override
  State<ViewPictureScreen> createState() => _ViewPictureScreenState();
}

class _ViewPictureScreenState extends State<ViewPictureScreen> {
  @override
  Widget build(BuildContext context) {
    String filename = widget.url.split('/').last;
    if (filename.contains('?')) {
      filename = filename.split('?').first;
    }
    String fileType = filename.split('.').last;
    //remove ?raw=1 from the end of filetypes if they exist
    if (fileType.contains('?')) {
      fileType = fileType.split('?').first;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(filename),
      ),
      body: Center(
        child: widget.fromFile == true
            ? Image.file(
                File(widget.url),
              )
            : CachedNetworkImage(
                imageUrl: widget.url,
                placeholder: (context, url) => Shimmer.fromColors(
                  baseColor: Colors.grey,
                  highlightColor: Colors.white,
                  child: const Icon(Icons.image, size: 100),
                ),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
      ),
    );
  }
}
