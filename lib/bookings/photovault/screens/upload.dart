import 'dart:io';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/photovault/file-manager-controller.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/bookings/photovault/screens/booking-image-preview.dart';
import 'package:shimmer/shimmer.dart';

class UploadManagerScreen extends StatelessWidget {
  final int bookingId;
  final String folderName;
  final String bookingStatus;
  UploadManagerScreen(
      {super.key,
      required this.bookingId,
      required this.folderName,
      required this.bookingStatus});

  bool? blur = false;
  PhotovaultController photovaultController = Get.find();
  FileManagerController filerManagerController =
      Get.put(FileManagerController());

  @override
  Widget build(BuildContext context) {
    filerManagerController.reset();
    photovaultController.setVariables(bookingId);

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
                  top: 30,
                  left: AlignmentConstants.getHorizontalPaddingWeb(context),
                  right: AlignmentConstants.getHorizontalPaddingWeb(context),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WebReusedWidgets.headingWidget("Upload Photos"),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 30),
                        child: totalImages(),
                      ),
                      imagesGridView(true)
                    ],
                  ),
                ))));
  }

  getError() {
    return filerManagerController.error.value != ""
        ? Container(
            padding: const EdgeInsets.only(bottom: 10),
            child: InfoWidget(
              content: filerManagerController.error.value,
              type: filerManagerController.isError.value == true
                  ? AppString.error
                  : AppString.success,
            ),
          )
        : const SizedBox.shrink();
  }

  Widget app(context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(
              bookingStatus != 'Confirmed' ? 'Edit Photos' : 'Upload Photos'),
          centerTitle: false,
          leading: backButton(context),
        ),
        body: Container(
            padding: const EdgeInsets.only(
              top: 20,
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding,
            ),
            color: ColorConsts.kBackgroundColor,
            child: Obx(() => SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      getError(),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 30),
                        child: totalImages(),
                      ),
                      const SizedBox(
                        height: 30,
                      ),
                      imagesGridView(false),
                    ],
                  ),
                ))));
  }

  Widget totalImages() => Text(
        '${filerManagerController.allFiles.length} Images total,${filerManagerController.pendingPhotos} uploading, ${filerManagerController.uploaded.value} uploaded',
        style: WebStyles.h6(),
      );

  Widget imagesGridView(isWeb) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: photovaultController.files.length + 1,
      shrinkWrap: true,
      gridDelegate: //auto increase the main axis count
          const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 300,
        childAspectRatio: 1 / 1,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      itemBuilder: (context, index) {
        if (index == 0) {
          return uploadPhotosButton(context, isWeb);
        }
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
                imageUrl: photovaultController.files[index - 1],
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

  Widget uploadPhotosButton(context, isWeb) {
    return GestureDetector(
      onTap: () => photovaultController.uploadImages(context, bookingId, isWeb),
      child: SizedBox(
        width: double.infinity,
        child: DottedBorder(
          color: ColorConsts.other,
          radius: const Radius.circular(AlignmentConstants.borderRadius),
          strokeWidth: 1,
          dashPattern: [3, 5],
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/icons/add.svg',
                  height: 26,
                  fit: BoxFit.fitWidth,
                  allowDrawingOutsideViewBox: true,
                ),
                const SizedBox(height: 10),
                Text('Upload photos',
                    textAlign: TextAlign.center,
                    style: AppStyles.body(
                        color: ColorConsts.kHeadingsAndLogosColor)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
