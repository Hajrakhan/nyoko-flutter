import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MyAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
            padding: EdgeInsets.only(
              top: 5,
              bottom: 5,
              left: AlignmentConstants.getHorizontalPaddingWeb(context),
              right: AlignmentConstants.getHorizontalPaddingWeb(context),
            ), //adjust the padding as you want

            child: AppBar(
              automaticallyImplyLeading: false,
              titleSpacing: 0.0,
              backgroundColor: Colors.black,
              title: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(AppString.appName, style: WebStyles.h4BoldInter()),
                  const SizedBox(
                    width: 20,
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 53, 50, 50),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 20),
                    ),
                    child: Text(
                      'Become a Photographer',
                      style: WebStyles.h10(
                          color: ColorConsts.kHeadingsAndLogosColor,
                          letterSpacing: 0.9),
                    ),
                  ),
                ],
              ),
              actions: [
                actionButton('Bookings', () {
                  PhotoshootController photoshootController = Get.find();
                  photoshootController.getBookingsBe();
                  GoRouter.of(context).push('/${AppRoutes.bookingsWeb}');
                }),
                actionButton('Notifications', () {}),
                actionButton('Inbox', () {}),
                actionButton('Profile', () {}),
              ],
            ) //or row/any widget
            ),
        const Divider(
          color:
              ColorConsts.kCardsColor, // Adjust the color to match your design
          thickness: 1, // Adjust the thickness as needed
          height: 0, // Ensures that the divider does not add extra space
        ),
      ],
    );
  }

  Widget actionButton(String text, Function onPressed) {
    return TextButton(
      style: TextButton.styleFrom(
          padding: EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          alignment: Alignment.centerLeft),
      onPressed: () => onPressed(),
      child: Text(text, style: WebStyles.h6()),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 10);
}
