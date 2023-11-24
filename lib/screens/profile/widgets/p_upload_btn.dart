import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget UploadPhotosButton(BuildContext context, Function() onPressedbtn) {
  return Container(
    // height: 200,
    width: double.infinity,
    child: DottedBorder(
      color: ColorConsts.other,
      radius: const Radius.circular(AlignmentConstants.borderRadius),
      strokeWidth: 1,
      dashPattern: [3, 5],
      child: GestureDetector(
        onTap: onPressedbtn,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgPicture.asset(
                'assets/icons/add.svg',
                height: 26,
                fit: BoxFit.fitWidth,
                allowDrawingOutsideViewBox: true,
              ),
              const SizedBox(height: 10),
              const Text(
                'Upload photos',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: kFontFamily,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
