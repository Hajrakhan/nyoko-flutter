import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nyoko/consts.dart';

Widget topGridIcome() {
  return Row(
    children: [
      Expanded(
        flex: 1,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              bottomLeft: Radius.circular(10),
            ),
            border: Border.all(
              color: kCardsColor,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(
                height: 20,
              ),
              const Text('Total Earned',
                  style: TextStyle(
                      color: kHeadingsAndLogosColor,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
              const SizedBox(
                height: 20,
              ),
              SvgPicture.asset(
                roundedTickIcon,
                height: 32,
                color: kHeadingsAndLogosColor,
              ),
              const SizedBox(
                height: 20,
              ),
              const Text('Pending Clearance',
                  style: TextStyle(
                      color: kHeadingsAndLogosColor,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
      Expanded(
        flex: 1,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border.all(
              color: kCardsColor,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(
                height: 20,
              ),
              const Text('Pending Clearance',
                  style: TextStyle(
                      color: kHeadingsAndLogosColor,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
              const SizedBox(
                height: 20,
              ),
              SvgPicture.asset(
                rankingIcon,
                height: 32,
                color: kHeadingsAndLogosColor,
              ),
              const SizedBox(
                height: 20,
              ),
              const Text('600',
                  style: TextStyle(
                      color: kHeadingsAndLogosColor,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
      Expanded(
        flex: 1,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),
            border: Border.all(
              color: kCardsColor,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(
                height: 20,
              ),
              const Text('Paid Out',
                  style: TextStyle(
                      color: kHeadingsAndLogosColor,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
              const SizedBox(
                height: 20,
              ),
              SvgPicture.asset(
                checklistsIcon,
                height: 32,
                color: kHeadingsAndLogosColor,
              ),
              const SizedBox(
                height: 20,
              ),
              const Text(
                'Clear',
                style: TextStyle(
                    color: kHeadingsAndLogosColor,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w600,
                    fontSize: 12),
              ),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
