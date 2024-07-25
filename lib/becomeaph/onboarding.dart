import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/becomeaph/becomePhotographer.dart';
import 'package:nyoko/packages/packages-controller.dart';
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
                  height: 500,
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
                          Get.delete<ProfileController>();
                          Get.delete<PackagesController>();

                          ProfileController profileController =
                              Get.put(ProfileController());
                          PackagesController packagesController =
                              Get.put(PackagesController());
                          await profileController.getProfilePortfolio();
                          packagesController.getPackages();
                          packagesController.resetControllers();

                          profileController.initializeController();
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
              ReusedWidgets.headingWidget("Your Application is in Review "),
              const SizedBox(height: 27),
              Text(
                  'We’re still reviewing your application and appreciate your patience. Once approved, we’ll let you know.',
                  style: AppStyles.smallBody(ColorConsts.kBodyTextColor)),
              const SizedBox(height: 50),
              Container(
                height: 140, // Adjust the height as needed
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/charts/checklist_100.png"),
                    fit: BoxFit.fitHeight,
                  ),
                ),
              ),
              const SizedBox(height: 70),
              buttonCustom(
                context: context,
                title: 'Done',
                onPressed: () async {
                  //pop two screens
                  Navigator.pop(context);
                },
              ),
              const SizedBox(
                height: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
