import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nyoko/consts.dart';

Widget storageConected(BuildContext context, String storageName, String email) {
  return Container(
    height: 200,
    width: MediaQuery.of(context).size.width,
    margin: const EdgeInsets.only(top: 20),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.black,
      borderRadius: BorderRadius.circular(15),
      //Kaccentcolor border
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          storageName,
          style: const TextStyle(
            color: kSecondaryColor,
            fontSize: 28,
            fontWeight: FontWeight.w600,
            fontFamily: kFontFamily,
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        const Text(
          'Conected as',
          style: TextStyle(
            color: kAccentColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: kFontFamily,
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        Text(
          email,
          style: const TextStyle(
            color: kSecondaryColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: kFontFamily,
          ),
        ),
        const SizedBox(
          height: 30,
        ),
        //full width rounded corner white button
        Container(
          height: 50,
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
            color: kSecondaryColor,
            borderRadius: BorderRadius.circular(26),
          ),
          child: const Center(
            child: Text(
              'Disconnect',
              style: TextStyle(
                color: kBackgroundColor,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontFamily: kFontFamily,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
