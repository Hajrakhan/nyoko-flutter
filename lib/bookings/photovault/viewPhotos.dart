import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/photovault/screens/booking-image-preview.dart';
import 'package:nyoko/bookings/photovault/viewPicture.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

class ViewPhotosScreen extends StatelessWidget {
  ViewPhotosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    PhotovaultController photovaultController = Get.find();
    return FlutterEasyLoading(
      child: Scaffold(
          appBar: AppBar(
            title: const Text('View Photos'),
            centerTitle: false,
            // leading: backButton(context),
          ),
          body: Container(
              padding: const EdgeInsets.only(
                top: 20,
                left: AlignmentConstants.horizontalPadding,
                right: AlignmentConstants.horizontalPadding,
              ),
              color: ColorConsts.kBackgroundColor,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Text('${photovaultController.files.length} Images total'),
                    const SizedBox(
                      height: 30,
                    ),
                    GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: photovaultController.files.length,
                      shrinkWrap: true,
                      gridDelegate: //auto increase the main axis count
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 300,
                        childAspectRatio: 1 / 1,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                      ),
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            bookingImagePreview(context, index - 1);
                          }
                          // PersistentNavBarNavigator.pushNewScreen(context,
                          //     screen: ViewPictureScreen(
                          //       url: photovaultController.files[index],
                          //       fromFile: false,
                          // )
                          // )
                          ,
                          child: Stack(
                            children: [
                              CachedNetworkImage(
                                imageUrl: photovaultController.files[index],
                                placeholder: (context, url) => Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    image: const DecorationImage(
                                      image: NetworkImage(
                                          'https://via.placeholder.com/150'),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                imageBuilder: (context, imageProvider) =>
                                    Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    image: DecorationImage(
                                      image: imageProvider,
                                      fit: BoxFit.cover,
                                      opacity: 1,
                                    ),
                                  ),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: Colors.grey[300],
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.error,
                                      color: Color.fromARGB(255, 18, 7, 7),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 7,
                                top: 7,
                                child: GestureDetector(
                                  onTap: () {
                                    //   // Handle download logic here
                                    photovaultController.downloadOneImage(
                                      photovaultController.files[index],
                                    );
                                  },
                                  child: CircleAvatar(
                                    radius: 15,
                                    backgroundColor:
                                        Colors.white.withOpacity(0.5),
                                    child: const Center(
                                      child: Icon(
                                        Icons.download,
                                        size: 18,
                                        color: Color.fromARGB(255, 64, 82, 64),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        );
                      },
                    )
                  ],
                ),
              ))),
    );
  }
}
