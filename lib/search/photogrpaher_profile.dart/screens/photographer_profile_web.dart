import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/template.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/messages/messaging.dart';
import 'package:nyoko/search/controller/home_controller.dart';
import 'package:nyoko/search/photogrpaher_profile.dart/photographer_controller.dart';
import 'package:nyoko/bookings/create-booking/create-booking-screen.dart';
import 'package:nyoko/packages/widgets/packageslider.dart';
import 'package:nyoko/search/photogrpaher_profile.dart/widgets/shimmer.dart';
import 'package:nyoko/search/widgets/slider.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/about-section.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/settings/profile/widgets/reviewSection.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import 'package:provider/provider.dart';
import 'package:readmore/readmore.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../Utils/consts/color_consts.dart';

import 'package:flutter/material.dart';

class PhotographerProfileWeb extends StatelessWidget {
  final int id;
  bool? fromChat;
  final TextEditingController _detailsController = TextEditingController();
  PhotographerController profileController = Get.find();

  PhotographerProfileWeb({
    Key? key,
    required this.fromChat,
    required this.id,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    print(MediaQuery.of(context).size.height * 0.04);
    return Scaffold(
      appBar: const MyAppBar(),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AlignmentConstants.getHorizontalPaddingWeb(context),
        ),
        child: Obx(() => profileController.loading.value == true
            ? Text('HEYYYYY')
            : Padding(
                padding: const EdgeInsets.only(top: 80),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: EdgeInsets.only(right: 15),
                                height: 145,
                                width: 145,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                      AlignmentConstants.borderRadius),
                                  child: CachedNetworkImage(
                                    imageUrl: profileController.profilePhoto,
                                    fit: BoxFit.cover,
                                    height: 145,
                                    width: 145,
                                  ),
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(top: 10),
                                    child: Text(profileController.fullName,
                                        style: WebStyles.h3Bold()),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        top: 10, bottom: 10),
                                    child: Text(profileController.homeLocation,
                                        style: WebStyles.h4()),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.star_rounded,
                                          color:
                                              ColorConsts.kPendingButtonColor),
                                      const SizedBox(width: 4),
                                      Text(profileController.getRating,
                                          style: WebStyles.h4()),
                                    ],
                                  ),
                                ],
                              )
                            ],
                          ),
                          SizedBox(height: 24),
                          Text(
                            'About',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Text(
                            profileController.about,
                            style: TextStyle(color: Colors.grey),
                          ),
                          SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {},
                            child: Text('Request A Booking'),
                          ),
                          SizedBox(height: 8),
                          TextButton(
                            onPressed: () {},
                            child: Text('Send a message instead.'),
                          ),
                          SizedBox(height: 24),
                          Text(
                            'Packages',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 16),
                          Card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    Image.network(
                                      'https://example.com/package.jpg', // Replace with actual image
                                      height: 150,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: CircleAvatar(
                                        backgroundColor: Colors.blue,
                                        child: Text('K'),
                                      ),
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Lifestyle',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'QAR 5001',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      SizedBox(height: 4),
                                      Text('30 pictures, all edited.'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          Expanded(
                            flex: 1,
                            child: Image.network(
                              'https://example.com/cover.jpg', // Replace with actual image
                              fit: BoxFit.cover,
                            ),
                          ),
                          SizedBox(height: 8),
                          Expanded(
                            flex: 2,
                            child: GridView.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                childAspectRatio: 1,
                              ),
                              itemCount: 6,
                              itemBuilder: (context, index) {
                                return Image.network(
                                  'https://example.com/image_$index.jpg', // Replace with actual image
                                  fit: BoxFit.cover,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
      ),
    );
  }
}
