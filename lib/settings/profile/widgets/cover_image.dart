import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';

Widget coverPic({required String url}) {
  return imageLoader(
    url,
    height: 150,
    width: Get.width,
    fit: BoxFit.cover,
    borderRadius: [6, 6, 6, 6],
  );
}
