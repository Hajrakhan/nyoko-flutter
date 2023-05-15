import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';

Widget noRequestFound() {
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 10),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
    width: double.infinity,
    height: 200,
    decoration: BoxDecoration(
      color: Colors.black,
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Icons.sentiment_dissatisfied,
          color: kSecondaryColor,
          size: 50,
        ),
        SizedBox(
          height: 10,
        ),
        Text('No request found!',
            style: TextStyle(
                color: kSecondaryColor,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 18)),
        SizedBox(
          height: 10,
        ),
        Text('You do not have any request yet, check again within some time!',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: kAccentColor,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                fontSize: 14)),
      ],
    ),
  );
}
