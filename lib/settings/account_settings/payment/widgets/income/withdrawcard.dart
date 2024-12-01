import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';

Widget withdrawCard(String? symbol, BuildContext context, int? amount, isWeb) {
  return isWeb
      ? WebReusedWidgets.headingWidget(
          "Revenue Generated: ${symbol} ${amount!.toStringAsFixed(0)}")
      : Container(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 40),
          decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
              border: Border.all(color: ColorConsts.kCardsColor),
              color: ColorConsts.kCardsColor),
          width: MediaQuery.of(context).size.width,
          margin: const EdgeInsets.only(top: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  '${symbol} ${amount!.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: ColorConsts.kHeadingsAndLogosColor,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    fontFamily: kFontFamily,
                  ),
                ),
              ),
              const SizedBox(
                height: 14,
              ),
              const Text(
                "This is how much you've earned through your photoshoots.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontSize: 12,
                  letterSpacing: 0.17,
                  fontWeight: FontWeight.w600,
                  fontFamily: kFontFamily,
                ),
              ),
            ],
          ),
        );
}
