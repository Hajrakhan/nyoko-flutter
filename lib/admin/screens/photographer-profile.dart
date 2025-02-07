// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:nyoko/Utils/admin-app-bar.dart';
// import 'package:nyoko/admin/admin-controlller.dart';

// class PhotographerProfileAdmin extends StatelessWidget {
//    PhotographerProfileAdmin({super.key});
//   AdminControlller adminControlller = Get.put(AdminControlller());
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: false,
//       extendBodyBehindAppBar: true,
//       extendBody: true,
//       appBar: AdminMyAppBar(),
//       body: FutureBuilder(
//           future: adminControlller.getPhotographerProfileById(id),
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return Padding(
//                 padding: EdgeInsets.symmetric(
//                   horizontal:
//                       AlignmentConstants.getHorizontalPaddingWeb(context),
//                 ),
//                 child: shimmerLoading(width1, width2, context),
//               );
//             }
//             return Obx(() => profileController.loading.value == true
//                 ? Padding(
//                     padding: EdgeInsets.symmetric(
//                       horizontal:
//                           AlignmentConstants.getHorizontalPaddingWeb(context),
//                     ),
//                     child: shimmerLoading(width1, width2, context),
//                   )
//                 : RawScrollbar(
//                     thumbColor: ColorConsts.kCardsColor,
//                     radius: Radius.circular(20),
//                     thumbVisibility: true,
//                     controller: yourScrollController,
//                     thickness: 10,
//                     trackVisibility: true,
//                     child: SingleChildScrollView(
//                       controller: yourScrollController,
//                       child: Padding(
//                           padding: EdgeInsets.only(
//                             top: 80,
//                             left: AlignmentConstants.getHorizontalPaddingWeb(
//                                 context),
//                             right: AlignmentConstants.getHorizontalPaddingWeb(
//                                 context),
//                           ),
//                           child: profileController
//                                       .photographerProfile.value.dataVerified ==
//                                   false
//                               ? userProfile(context)
//                               : Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Container(
//                                       width: width1,
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           profileDetailSection(context),
//                                           if (profileController.about != null &&
//                                               profileController.about != "")
//                                             Column(
//                                               crossAxisAlignment:
//                                                   CrossAxisAlignment.start,
//                                               children: [
//                                                 ProfileHeading.web("About"),
//                                                 Padding(
//                                                   padding:
//                                                       const EdgeInsets.only(
//                                                     bottom: 20,
//                                                   ),
//                                                   child: Text(
//                                                     profileController.about ??
//                                                         "",
//                                                     style: WebStyles.h7(),
//                                                   ),
//                                                 ),
//                                               ],
//                                             ),
//                                           if (profileController
//                                               .photographerProfile
//                                               .value
//                                               .bookingItems!
//                                               .isNotEmpty)
//                                             Column(
//                                               crossAxisAlignment:
//                                                   CrossAxisAlignment.start,
//                                               children: [
//                                                 requestABooking(
//                                                     profileController
//                                                         .photographerProfile
//                                                         .value,
//                                                     context),
//                                                 ProfileHeading.web("Packages"),
//                                                 profileController
//                                                         .photographerProfile
//                                                         .value
//                                                         .bookingItems!
//                                                         .isNotEmpty
//                                                     ? PackagesSliderWeb(
//                                                         isWeb: true,
//                                                         width1: width1,
//                                                         photographerFullProfile:
//                                                             profileController
//                                                                 .photographerProfile
//                                                                 .value,
//                                                       )
//                                                     : const Center(
//                                                         child: Text(
//                                                           'This photographer has no packages',
//                                                           style: TextStyle(
//                                                             fontSize: 15,
//                                                             color: ColorConsts
//                                                                 .kBodyTextColor,
//                                                             fontFamily:
//                                                                 kFontFamily,
//                                                             fontWeight:
//                                                                 FontWeight.w600,
//                                                           ),
//                                                         ),
//                                                       ),
//                                               ],
//                                             ),
//                                           Container(
//                                               width: MediaQuery.of(context)
//                                                       .size
//                                                       .width *
//                                                   0.4,
//                                               child: ReviewSectionWeb()),
//                                         ],
//                                       ),
//                                     ),
//                                     SizedBox(
//                                       width: AlignmentConstants
//                                           .getHorizontalPaddingWeb(context),
//                                     ),
//                                     Container(
//                                       width: width2,
//                                       child: Column(
//                                         children: [
//                                           profileController.coverPhoto == null
//                                               ? SizedBox()
//                                               : Container(
//                                                   width: width2,
//                                                   height: MediaQuery.of(context)
//                                                           .size
//                                                           .height *
//                                                       0.6,
//                                                   child: ClipRRect(
//                                                     child: CachedNetworkImage(
//                                                       imageUrl:
//                                                           profileController
//                                                               .coverPhoto!,
//                                                       fit: BoxFit.cover,
//                                                     ),
//                                                   ),
//                                                 ),
//                                           const SizedBox(height: 15),
//                                           itemGrid(width2),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 )),
//                     ),
//                   ));
//           }),
//     );
//   }
// }
