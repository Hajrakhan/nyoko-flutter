// import 'dart:io';

// import 'dart:io';

// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_easyloading/flutter_easyloading.dart';
// import 'package:get/get.dart';
// import 'package:nyoko/Utils/consts/alignment_consts.dart';
// import 'package:nyoko/Utils/consts/color_consts.dart';
// import 'package:nyoko/Utils/consts/web-styles.dart';
// import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
// import 'package:nyoko/auth/widgets/web-resued-widget.dart';
// import 'package:nyoko/Utils/eliminated-functionality/photovault-controller.dart';
// import 'package:nyoko/bookings/photovault/screens/images-preview.dart';
// import 'package:shimmer/shimmer.dart';

// import 'package:nyoko/Utils/web-functions.dart'
//     if (dart.library.io) 'package:nyoko/Utils/random.dart' as functions;
// import 'package:url_launcher/url_launcher.dart';

// class ViewPhotosScreen extends StatelessWidget {
//   ViewPhotosScreen({super.key, required this.bookingId});
//   int bookingId;
//   PhotovaultController photovaultController = Get.find();

//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(builder: (context, constraints) {
//       if (constraints.maxWidth > 600) {
//         return web(context);
//       } else {
//         return app(context);
//       }
//     });
//   }

//   Widget web(context) {
//     final yourScrollController = ScrollController();

//     return Scaffold(
//         appBar: MyAppBar(),
//         body: RawScrollbar(
//           thumbColor: ColorConsts.kCardsColor,
//           radius: const Radius.circular(20),
//           thumbVisibility: true,
//           controller: yourScrollController,
//           thickness: 10,
//           trackVisibility: true,
//           child: SingleChildScrollView(
//             controller: yourScrollController,
//             child: Container(
//                 padding: EdgeInsets.only(
//                   top: 50,
//                   left: AlignmentConstants.getHorizontalPaddingWeb(context),
//                   right: AlignmentConstants.getHorizontalPaddingWeb(context),
//                 ),
//                 child: Column(
//                     mainAxisAlignment: MainAxisAlignment.start,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       WebReusedWidgets.headingWidget("View Photos"),
//                       if (photovaultController.files.isEmpty)
//                         FutureBuilder(
//                             future:
//                                 photovaultController.getDeliverables(bookingId),
//                             builder: (context, snapshot) {
//                               if (snapshot.connectionState ==
//                                   ConnectionState.waiting) {
//                                 return loading();
//                               } else {
//                                 return webWidget();
//                               }
//                             }),
//                       if (photovaultController.files.isNotEmpty) webWidget()
//                     ])),
//           ),
//         ));
//   }

//   webWidget() {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.start,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: const EdgeInsets.symmetric(vertical: 30),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.start,
//             children: [
//               totalImages(),
//             ],
//           ),
//         ),
//         imagesGridView(true)
//       ],
//     );
//   }

//   Widget app(context) {
//     return Scaffold(
//         appBar: AppBar(
//           title: const Text('View Photos'),
//           centerTitle: false,
//         ),
//         body: Container(
//             padding: const EdgeInsets.only(
//               top: 20,
//               left: AlignmentConstants.horizontalPadding,
//               right: AlignmentConstants.horizontalPadding,
//             ),
//             color: ColorConsts.kBackgroundColor,
//             child: SingleChildScrollView(
//               child: Column(
//                 children: [
//                   totalImages(),
//                   const SizedBox(
//                     height: 30,
//                   ),
//                   imagesGridView(false),
//                   AlignmentConstants().bottomPaddingConst(context)
//                 ],
//               ),
//             )));
//   }

//   Widget totalImages() => Text(
//         '${photovaultController.files.length} Images total',
//         style: WebStyles.h6(),
//       );

//   Widget imagesGridView(isWeb) {
//     return GridView.builder(
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: photovaultController.files.length,
//       shrinkWrap: true,
//       gridDelegate: //auto increase the main axis count
//           const SliverGridDelegateWithMaxCrossAxisExtent(
//         maxCrossAxisExtent: 300,
//         childAspectRatio: 1 / 1,
//         crossAxisSpacing: 20,
//         mainAxisSpacing: 20,
//       ),
//       itemBuilder: (context, index) {
//         return GestureDetector(
//           onTap: () {
//             print("bvcxdftgyhuiuhvgfctgyui");
//             BookingImagePreviews().view(
//                 context: context,
//                 initialIndex: index,
//                 imageUrls: photovaultController.files,
//                 isWeb: isWeb,
//                 isUser: true);
//           },
//           child: Stack(
//             children: [
//               CachedNetworkImage(
//                 imageUrl: photovaultController.files[index],
//                 placeholder: (context, url) => Shimmer.fromColors(
//                   baseColor: ColorConsts.kCardsColor,
//                   highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: ColorConsts.kCardsColor,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                   ),
//                 ),
//                 imageBuilder: (context, imageProvider) => Container(
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(10),
//                     image: DecorationImage(
//                       image: imageProvider,
//                       fit: BoxFit.cover,
//                       opacity: 1,
//                     ),
//                   ),
//                 ),
//                 errorWidget: (context, url, error) => Container(
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(10),
//                     color: Colors.grey[300],
//                   ),
//                   child: const Center(
//                     child: Icon(
//                       Icons.error,
//                       color: Color.fromARGB(255, 18, 7, 7),
//                     ),
//                   ),
//                 ),
//               ),
//               Positioned(
//                 right: 0,
//                 top: 0,
//                 child: GestureDetector(
//                     onTap: () async {
//                       if (kIsWeb) {
//                         await functions.WebFunctions().saveImageFromViewphotos(
//                           context,
//                           photovaultController.files[index],
//                         );
//                       } else {
//                         await PhotovaultController().downloadOneImage(
//                           photovaultController.files[index],
//                         );
//                       }
//                     },
//                     child: Container(
//                       padding: EdgeInsets.all(12),
//                       child: CircleAvatar(
//                         radius: 15,
//                         backgroundColor: Colors.white.withOpacity(0.5),
//                         child: const Center(
//                           child: Icon(
//                             Icons.download,
//                             size: 18,
//                             color: Color.fromARGB(255, 64, 82, 64),
//                           ),
//                         ),
//                       ),
//                     )),
//               )
//             ],
//           ),
//         );
//       },
//     );
//   }
// }

// loading() {
//   return Column(
//     children: [
//       const Padding(
//         padding: EdgeInsets.symmetric(vertical: 30),
//       ),
//       GridView.builder(
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: 5,
//           shrinkWrap: true,
//           gridDelegate: //auto increase the main axis count
//               const SliverGridDelegateWithMaxCrossAxisExtent(
//             maxCrossAxisExtent: 300,
//             childAspectRatio: 1 / 1,
//             crossAxisSpacing: 20,
//             mainAxisSpacing: 20,
//           ),
//           itemBuilder: (context, index) {
//             return Shimmer.fromColors(
//               baseColor: Colors.grey.withOpacity(0.5),
//               highlightColor: Colors.grey.withOpacity(0.3),
//               child: Container(
//                 width: MediaQuery.of(context).size.width,
//                 margin: EdgeInsets.all(8),
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(10),
//                   color: ColorConsts.kCardsColor,
//                 ),
//               ),
//             );
//           }),
//     ],
//   );
// }
