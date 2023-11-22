import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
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
              Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                        width: 1, color: ColorConsts.kBodyTextColor)),
                child: const Icon(
                  Icons.add_rounded,
                  color: ColorConsts.kBodyTextColor,
                  size: 30,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Upload photos',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorConsts.kBodyTextColor,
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
