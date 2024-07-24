import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/becomeaph/becomePhotographer.dart';
import 'package:nyoko/becomeaph/checklist-become-photographer.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/settings/profile/controller/porfolio_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:onboarding/onboarding.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

class OnboardasPhotographer extends StatefulWidget {
  const OnboardasPhotographer({super.key});

  @override
  State<OnboardasPhotographer> createState() => _OnboardasPhotographerState();
}

class _OnboardasPhotographerState extends State<OnboardasPhotographer> {
  SettingController settingController = Get.find();
  final List data = [
    {
      'title': 'Your new headquarters',
      'description':
          'Better control all in one place with a detailed dashboard that lets you see your active, past and cancelled bookings at a glance. Gain insights and detailed reporting to help monitor booking volume and profits generated.',
      'image': 'assets/onboard1.png'
    },
    {
      'title': 'Automation',
      'description':
          'Streamline the booking process for photoshoots and save countless hours on operational tasks with automatic receipt and invoices.',
      'image': 'assets/onboard2.png'
    },
    {
      'title': 'Always in control',
      'description':
          'Choose the dates and times you are available to shoot. Accept and decline bookings based on your preference.',
      'image': 'assets/onboard3.png'
    }
  ];
  late int currentIndex;
  late int currentIndex1 = 0;

  //change the index of the carousel
  void changeIndex(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  @override
  void initState() {
    currentIndex = 0;
    FirebaseAnalytics.instance
        .logScreenView(screenName: 'OnboardasPhotographer');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: settingController.isProfileSubmittedForApproval(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox();
          } else if (snapshot.data == "success") {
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
                    child: Container(
                  height: 400,
                  child: Onboarding(
                    startPageIndex: currentIndex1,
                    pages: [profileSubmitted(context)],
                  ),
                )));
          } else {
            return Scaffold(
                appBar: AppBar(
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.close,
                          color: ColorConsts.kHeadingsAndLogosColor),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
                body: SingleChildScrollView(
                    child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SettingsReusedWidgets.headingCommon(
                          'Become a Photographer'),
                    ),
                    const SizedBox(height: 27),
                    SizedBox(
                      height: 205,
                      child: CarouselSlider(
                        options: CarouselOptions(
                          height: 205,
                          pauseAutoPlayOnManualNavigate: true,
                          viewportFraction: 1,
                          onPageChanged: (index, reason) {
                            changeIndex(index);
                          },
                        ),
                        items: [
                          Image.asset(
                            'assets/onboard1.png',
                            fit: BoxFit.cover,
                          ),
                          Image.asset(
                            'assets/onboard2.png',
                            fit: BoxFit.cover,
                          ),
                          Image.asset(
                            'assets/onboard3.png',
                            fit: BoxFit.cover,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: AnimatedTextKit(
                        key: ValueKey<int>(currentIndex),
                        animatedTexts: [
                          TyperAnimatedText(
                            data[currentIndex]['title'],
                            textStyle: const TextStyle(
                              color: ColorConsts.kHeadingsAndLogosColor,
                              fontSize: 24,
                              fontFamily: "latoregular",
                              fontWeight: FontWeight.w700,
                              height: 1.5,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                        totalRepeatCount: 1,
                        pause: const Duration(milliseconds: 600),
                        displayFullTextOnTap: true,
                        stopPauseOnTap: true,
                      ),
                    ),
                    const SizedBox(height: 27),
                    Container(
                      height: 180,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Center(
                        child: AnimatedTextKit(
                          key: ValueKey<int>(currentIndex),
                          animatedTexts: [
                            TyperAnimatedText(
                              data[currentIndex]['description'],
                              textStyle: const TextStyle(
                                color: ColorConsts.kBodyTextColor,
                                fontSize: 16,
                                fontFamily: "latoregular",
                                fontWeight: FontWeight.w400,
                                height: 1.5,
                                letterSpacing: 1,
                              ),
                              speed: const Duration(milliseconds: 1),
                            ),
                          ],
                          totalRepeatCount: 1,
                          pause: const Duration(milliseconds: 600),
                          displayFullTextOnTap: true,
                          stopPauseOnTap: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 70),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: buttonCustom(
                        context: context,
                        title: "Let’s start",
                        onPressed: () async {
                          EasyLoading.show(status: "Loading");
                          ProfileController profileController =
                              Get.put(ProfileController());
                          await profileController.getProfilePortfolio();
                          profileController.portfolioController.error.value =
                              "";
                          profileController.initializeController();
                          PackagesController packagesController =
                              Get.put(PackagesController());
                          packagesController.resetControllers();
                          EasyLoading.dismiss();
                          PersistentNavBarNavigator.pushNewScreen(context,
                              screen: const BecomePhotographerScreen());
                        },
                      ),
                    ),
                    const SizedBox(
                      height: 30,
                    )
                  ],
                )));
          }
        });
  }

  PageModel profileSubmitted(context) {
    return PageModel(
      widget: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingsReusedWidgets.headingCommon("Profile Submitted"),
              const SizedBox(height: 27),
              const Text(
                'Your profile is already submitted for approval. We will get back to you within 24 hours. ',
                style: TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontSize: 16,
                  fontFamily: "latoregular",
                  fontWeight: FontWeight.w400,
                  height: 1.8,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'In the meantime, you can pick up where you left off. ',
                style: TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontSize: 16,
                  fontFamily: "latoregular",
                  fontWeight: FontWeight.w400,
                  height: 1.8,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 48),
              const SizedBox(
                height: 30,
              )
            ],
          ),
        ),
      ),
    );
  }
}
