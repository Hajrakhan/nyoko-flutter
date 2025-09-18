import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/not-used-screen/becomeaph/widgets/become-photo-widgets.dart';
import 'package:onboarding/onboarding.dart';

class MessageBecomePhotographer {
  sumbitProfileMessage(context, isWeb) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment:
            isWeb ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          ReusedWidgets.headingWidget("Application Submitted Successfully"),
          const SizedBox(height: 27),
          Text(
              'Thanks for completing all required steps to become a photographer. We’ll get back to you within 24 hours.',
              textAlign: isWeb ? TextAlign.center : TextAlign.start,
              style: AppStyles.smallBody(
                ColorConsts.kBodyTextColor,
              )),
          const SizedBox(height: 50),
          Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height *
                0.25, // Adjust the height as needed
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/charts/checklist_100.png"),
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 50),
          buttonCustom(
            context: context,
            title: 'Done',
            onPressed: () async {
              Navigator.of(context, rootNavigator: true).pop();
              GoRouter.of(context).go('/${AppRoutes.homeScreen}');
            },
          ),
          const SizedBox(
            height: 30,
          )
        ],
      ),
    );
  }

  profileInReview(context, isWeb) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment:
            isWeb ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          ReusedWidgets.headingWidget("Your Application is in Review "),
          const SizedBox(height: 15),
          Text(
              'We’re still reviewing your application and appreciate your patience. Once approved, we’ll let you know.',
              textAlign: isWeb ? TextAlign.center : TextAlign.start,
              style: AppStyles.smallBody(ColorConsts.kBodyTextColor)),
          SizedBox(height: MediaQuery.of(context).size.height * 0.07),
          Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height *
                0.25, // Adjust the height as needed
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/charts/checklist_100.png"),
                fit: BoxFit.contain,
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).size.height * 0.07),
          buttonCustom(
            context: context,
            title: 'Done',
            onPressed: () async {
              Navigator.pop(context);
            },
          ),
          const SizedBox(
            height: 20,
          ),
        ],
      ),
    );
  }
}

class ProfileInReviewApp extends StatelessWidget {
  const ProfileInReviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: SingleChildScrollView(
            child: SizedBox(
          height: 500,
          child: Onboarding(
            startPageIndex: 0,
            pages: [
              PageModel(
                widget: SingleChildScrollView(
                    child: MessageBecomePhotographer()
                        .profileInReview(context, false)),
              )
            ],
          ),
        )));
  }
}
