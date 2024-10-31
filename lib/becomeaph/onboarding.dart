import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/becomeaph/become-photo-controller.dart';
import 'package:nyoko/becomeaph/becomePhotographer.dart';
import 'package:nyoko/becomeaph/widgets/message.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:onboarding/onboarding.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';

class OnboardasPhotographer extends StatefulWidget {
  const OnboardasPhotographer({super.key});

  @override
  State<OnboardasPhotographer> createState() => _OnboardasPhotographerState();
}

class _OnboardasPhotographerState extends State<OnboardasPhotographer> {
  SettingController settingController = Get.find();
  final List data = [
    {
      'title': 'Your New Headquarters',
      'description':
          'Better control all in one place with a detailed dashboard that lets you see your active, past and cancelled bookings at a glance. Gain insights and detailed reporting to help monitor booking volume and profits generated.',
      'image': 'assets/onboard1.png',
      'webImage': 'assets/onboard/onboard_web1.png'
    },
    {
      'title': 'Automation',
      'description':
          'Streamline the booking process for photoshoots and save countless hours on operational tasks with automatic receipt and invoices.',
      'image': 'assets/onboard2.png',
      'webImage': 'assets/onboard/onboard_web2.png'
    },
    {
      'title': 'Always In Control',
      'description':
          'Choose the dates and times you are available to shoot. Accept and decline bookings based on your preference.',
      'image': 'assets/onboard3.png',
      'webImage': 'assets/onboard/onboard_web3.png'
    }
  ];
  late int currentIndex;
  late int currentIndex1 = 0;

  void changeIndex(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  @override
  void initState() {
    currentIndex = 0;
    // FirebaseAnalytics.instance
    //     .logScreenView(screenName: 'OnboardasPhotographer');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return web(context);
      } else {
        return app(context);
      }
    });
  }

  Widget web(
    context,
  ) {
    final yourScrollController = ScrollController();

    return Scaffold(
        appBar: MyAppBar(),
        body: RawScrollbar(
          thumbColor: ColorConsts.kCardsColor,
          radius: const Radius.circular(20),
          thumbVisibility: true,
          controller: yourScrollController,
          thickness: 10,
          trackVisibility: true,
          child: SingleChildScrollView(
            child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal:
                      AlignmentConstants.getHorizontalPaddingWeb(context),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.only(top: 30, bottom: 20),
                      child: WebReusedWidgets.headingWidget(
                          'Become a Photographer'),
                    ),
                    Container(
                      child: CarouselSlider(
                          options: CarouselOptions(
                            aspectRatio: 16 / 7,
                            animateToClosest: false,
                            viewportFraction: 1.0,
                            autoPlay: true,
                            autoPlayInterval: const Duration(seconds: 4),
                            autoPlayAnimationDuration:
                                const Duration(milliseconds: 300),
                            autoPlayCurve: Curves.fastOutSlowIn,
                            enlargeCenterPage: true,
                            scrollDirection: Axis.horizontal,
                          ),
                          items: data
                              .asMap()
                              .map((i, element) => MapEntry(i, Builder(
                                    builder: (BuildContext context) {
                                      return Column(
                                        children: [
                                          Container(
                                            width: MediaQuery.of(context)
                                                .size
                                                .width,
                                            margin: EdgeInsets.symmetric(
                                              horizontal: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.09,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: GestureDetector(
                                              onTap: () {},
                                              child: Image.asset(
                                                  data[i]['webImage'],
                                                  fit: BoxFit.cover,
                                                  height: MediaQuery.of(context)
                                                          .size
                                                          .height *
                                                      0.3),
                                            ),
                                          ),
                                          Container(
                                              padding: const EdgeInsets.only(
                                                  top: 10, bottom: 20),
                                              color: Colors.black54,
                                              child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children:
                                                      List<Widget>.generate(
                                                          data.length,
                                                          (index) => Padding(
                                                                padding: const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        5),
                                                                child: InkWell(
                                                                  onTap: () {},
                                                                  child:
                                                                      CircleAvatar(
                                                                    radius: i ==
                                                                            index
                                                                        ? 6
                                                                        : 3,
                                                                    backgroundColor: i ==
                                                                            index
                                                                        ? ColorConsts
                                                                            .kTextColor
                                                                        : Colors
                                                                            .grey,
                                                                  ),
                                                                ),
                                                              )))),
                                          getTitle(data[i]['title']),
                                          Container(
                                            padding: const EdgeInsets.only(
                                                top: 10, bottom: 20),
                                            width: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.6,
                                            child: Center(
                                                child: getDes(
                                                    data[i]['description'],
                                                    true)),
                                          ),
                                          SizedBox(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.2,
                                              child: letsStartButton(true)),
                                        ],
                                      );
                                    },
                                  )))
                              .values
                              .toList()),
                    )
                  ],
                )),
          ),
        ));
  }

  Widget app(context) {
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
                    child: SizedBox(
                  height: 500,
                  child: Onboarding(
                    startPageIndex: currentIndex1,
                    pages: [profileSubmitted(context)],
                  ),
                )));
          } else {
            return Scaffold(
                appBar: appBar(),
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
                        child: getTitle(data[currentIndex]['title'])),
                    Container(
                      height: 180,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Center(
                          child:
                              getDes(data[currentIndex]['description'], false)),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 70, bottom: 30),
                      child: letsStartButton(false),
                    )
                  ],
                )));
          }
        });
  }

  appBar() {
    return AppBar(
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
    );
  }

  getTitle(title) {
    return AnimatedTextKit(
      key: ValueKey<int>(currentIndex),
      animatedTexts: [
        TyperAnimatedText(
          title,
          textStyle: const TextStyle(
            color: ColorConsts.kHeadingsAndLogosColor,
            fontSize: 24,
            fontFamily: kFontFamily,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
      totalRepeatCount: 1,
      pause: const Duration(milliseconds: 600),
      displayFullTextOnTap: true,
      stopPauseOnTap: true,
    );
  }

  getDes(des, isWeb) {
    return AnimatedTextKit(
      key: ValueKey<int>(currentIndex),
      animatedTexts: [
        TyperAnimatedText(
          des,
          textAlign: isWeb ? TextAlign.center : TextAlign.start,
          textStyle: const TextStyle(
            color: ColorConsts.kBodyTextColor,
            fontSize: 16,
            fontFamily: kFontFamily,
            fontWeight: FontWeight.w400,
          ),
          speed: const Duration(milliseconds: 1),
        ),
      ],
      totalRepeatCount: 1,
      pause: const Duration(milliseconds: 600),
      displayFullTextOnTap: true,
      stopPauseOnTap: true,
    );
  }

  letsStartButton(isWeb) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: buttonCustom(
        context: context,
        title: "Let’s start",
        onPressed: () async {
          EasyLoading.show(status: "Loading");
          Get.delete<ProfileController>();
          Get.delete<PackagesController>();
          Get.delete<BecomePhotographerController>();
          ProfileController profileController = Get.put(ProfileController());
          PackagesController packagesController = Get.put(PackagesController());
          await profileController.getProfilePortfolio();
          packagesController.getPackages();
          packagesController.resetControllers();
          EasyLoading.dismiss();

          profileController.initializeController();
          if (isWeb) {
            GoRouter.of(context)
                .push('/${AppRoutes.becomePhotographerScreenWeb}');
          } else {
            PersistentNavBarNavigator.pushNewScreen(context,
                screen: const BecomePhotographerScreen());
          }
        },
      ),
    );
  }

  PageModel profileSubmitted(context) {
    return PageModel(
      widget: SingleChildScrollView(
          child: MessageBecomePhotographer().profileInReview(context, false)),
    );
  }
}
