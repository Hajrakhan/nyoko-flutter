import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
          padding: EdgeInsets.symmetric(
              horizontal: AlignmentConstants.horizontalPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              options("Post a Photo on the Map",
                  "Upload a photo with a location", "Post Photo", () {
                GoRouter.of(context).go(
                    '/${AppRoutes.addScreenRoute}/${AppRoutes.addPhotoScreen}');
              }),
              SizedBox(height: 30),
              options("Book a Photoshoot",
                  "Request a professional photographer", "Book Now", () {
                GoRouter.of(context).go(
                    '/${AppRoutes.addScreenRoute}/${AppRoutes.bookScreenRoute}');
              }),
              SizedBox(height: 30),
              options("Business? Get in Touch",
                  "Contact us for photography services", "Contact Us", () {
                GoRouter.of(context).go(
                    '/${AppRoutes.addScreenRoute}/${AppRoutes.getInTouchScreen}');
              }),
            ],
          )),
    );
  }

  Widget options(
      String title, String body, String buttonText, Function onPressed) {
    return Container(
        padding: EdgeInsets.only(top: 20, bottom: 30, left: 20, right: 20),
        decoration: BoxDecoration(
          color: ColorConsts.kCardsColor,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            title,
            style: AppStyles.headingSemiBold(letterSpacing: 2),
          ),
          SizedBox(height: 8),
          Text(
            body,
            style: AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor),
          ),
          SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => {FocusScope.of(context).unfocus(), onPressed!()},
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConsts.blueColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Text(buttonText,
                  style: AppStyles.bodySemiBold(
                      color: ColorConsts.kHeadingsAndLogosColor)),
            ),
          )
        ]));
  }
}
