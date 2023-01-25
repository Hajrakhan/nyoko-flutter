import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nyoko/consts.dart';

Widget withdrawCard(BuildContext context) {
  return Container(
    width: MediaQuery.of(context).size.width,
    margin: const EdgeInsets.only(top: 20),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.black,
      borderRadius: BorderRadius.circular(15),
      //Kaccentcolor border
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Available Funds: \$5,200 USD',
          style: TextStyle(
            color: kSecondaryColor,
            fontSize: 28,
            fontWeight: FontWeight.w600,
            fontFamily: kFontFamily,
          ),
        ),
        const SizedBox(
          height: 10,
        ),

        Text(
          'A minimum balance of \$50 is required for withdrawal.',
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
              'Withdraw',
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
