import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/photovault/screens/booking-image-preview.dart';
import 'package:shimmer/shimmer.dart';

class ViewPhotosScreen extends StatelessWidget {
  ViewPhotosScreen({super.key});
  PhotovaultController photovaultController = Get.find();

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

  Widget web(context) {
    return FlutterEasyLoading(
        child: Scaffold(
            appBar: MyAppBar(),
            body: Container(
                padding: EdgeInsets.only(
                  top: 50,
                  left: AlignmentConstants.getHorizontalPaddingWeb(context),
                  right: AlignmentConstants.getHorizontalPaddingWeb(context),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WebReusedWidgets.headingWidget("View Photos"),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 30),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            totalImages(),
                            Row(
                              children: [
                                SvgPicture.asset(
                                  'assets/icons/download.svg',
                                  height: 20,
                                  width: 20,
                                  color: ColorConsts.kAcceptButtonColor,
                                ),
                                const SizedBox(
                                  width: 10,
                                ),
                                Text(
                                  "Download All",
                                  style: WebStyles.h6(
                                      color: ColorConsts.kAcceptButtonColor),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                      imagesGridView()
                    ],
                  ),
                ))));
  }

  Widget app(context) {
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
                    totalImages(),
                    const SizedBox(
                      height: 30,
                    ),
                    imagesGridView()
                  ],
                ),
              ))),
    );
  }

  Widget totalImages() => Text(
        '${photovaultController.files.length} Images total',
        style: WebStyles.h6(),
      );

  Widget imagesGridView() {
    return GridView.builder(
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
                placeholder: (context, url) => Shimmer.fromColors(
                  baseColor: ColorConsts.kCardsColor,
                  highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
                  child: Container(
                    decoration: BoxDecoration(
                      color: ColorConsts.kCardsColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                imageBuilder: (context, imageProvider) => Container(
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
                    kIsWeb
                        ? photovaultController.downloadOneImageWeb(
                            photovaultController.files[index],
                          )
                        :
                        //   // Handle download logic here
                        photovaultController.downloadOneImage(
                            photovaultController.files[index],
                          );
                  },
                  child: CircleAvatar(
                    radius: 15,
                    backgroundColor: Colors.white.withOpacity(0.5),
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
    );
  }
}
