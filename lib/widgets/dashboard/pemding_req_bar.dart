import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';

Widget pendinReqBarDesktop(BuildContext context, String count) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text('$count Pending Requests',
          style: const TextStyle(
              color: kSecondaryColor,
              fontFamily: kFontFamily,
              fontWeight: FontWeight.w400,
              fontSize: 14)),
      TextButton(
        onPressed: () {
          Navigator.popAndPushNamed(context, '/photoshoots');
        },
        child: const Text(
          'View All',
          style: TextStyle(
              color: kSecondaryColor,
              fontFamily: kFontFamily,
              fontWeight: FontWeight.w600,
              fontSize: 14),
        ),
      ),
    ],
  );
}
