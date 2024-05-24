// // ignore: must_be_immutable
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_easyloading/flutter_easyloading.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:flutter_rating_bar/flutter_rating_bar.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import 'package:go_router/go_router.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:nyoko/Utils/consts/text_consts/app_strings.dart';
// import 'package:nyoko/Utils/consts/color_consts.dart';
// import 'package:nyoko/Utils/validators.dart';
// import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
// import 'package:nyoko/bookings/photovault/file-manager-controller.dart';
// import 'package:nyoko/models/photogapherProfile.dart';
// import 'package:nyoko/providers/bookings.dart';
// import 'package:nyoko/providers/photovault.dart';
// import 'package:nyoko/providers/upload.dart';
// import 'package:nyoko/screens/widgets/button.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:provider/provider.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:nyoko/settings/profile/profile-controller.dart';

// import '../../Utils/consts/alignment_consts.dart';
// import '../../Utils/styles/consts.dart';
// import '../../Utils/consts/routes.dart';
// import '../../widgets/infowidget.dart';
// import 'widgets/map-view-screen.dart';
// import 'widgets/reused-widgets.dart';

// // ignore: must_be_immutable
// class ShootDetailScreen extends StatefulWidget {
//   final int bookingId;
//   Function()? onPressed;

//   ShootDetailScreen({super.key, required this.bookingId, this.onPressed});

//   @override
//   State<ShootDetailScreen> createState() => _PhotoshootDetailsScreenState();
// }

// class _PhotoshootDetailsScreenState extends State<ShootDetailScreen> {
//   String? error;
//   bool? isError;
//   int ratingSelected = 0;
//   final formKey = GlobalKey<FormState>();
//   final TextEditingController reviewController = TextEditingController();

//   @override
//   void initState() {
//     // Provider.of<PhotoVaultP>(context, listen: false)
//     //     .getDeliverables(widget.bookingId);

//     super.initState();
//     if (Provider.of<BookingP>(context, listen: false).selectedBooking == null) {
//       Provider.of<BookingP>(context, listen: false)
//           .getBookingByIdBe(widget.bookingId);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ProfileController().isVerifiedPhotographer == true
//         ? shootDetailPhotographer(onPressed: () {})
//         : shootDetailUser(
//             onPressed: widget.onPressed!,
//           );
//   }

//   Widget shootDetailUser({onPressed}) {
//     List<Review> reviews = [];
//     double averageRating = reviews.isNotEmpty
//         ? reviews
//                 .map((e) => e.rating)
//                 .reduce((value, element) => value! + element!)! /
//             reviews.length
//         : 0;
//     return Scaffold(
//         //app bar simpleno text
//         appBar: AppBar(
//           title: const Text(''),
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           leading: Padding(
//               padding: const EdgeInsets.only(left: 10),
//               child: IconButton(
//                   icon: const Icon(Icons.arrow_back_ios),
//                   onPressed: () {
//                     GoRouter.of(context).pop();
//                   })),
//         ),
//         body: SingleChildScrollView(child:
//             Consumer<BookingP>(builder: (context, BookingP booking, child) {
//           if (booking.isLoading == false) {
//             EasyLoading.dismiss();
//             return Container(
//               width: MediaQuery.of(context).size.width,
//               margin: const EdgeInsets.only(
//                 left: AlignmentConstants.horizontalPadding,
//                 right: AlignmentConstants.horizontalPadding,
//               ),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   error != null
//                       ? Container(
//                           padding: const EdgeInsets.only(bottom: 10),
//                           child: InfoWidget(
//                             content: error!,
//                             type: isError == true
//                                 ? AppString.error
//                                 : AppString.success,
//                           ),
//                         )
//                       : const SizedBox.shrink(),
//                   //booking details card

//                   CommonWidgets.topCard(
//                       profilePicture:
//                           booking.selectedBooking!.photographer?.profilePhoto,
//                       name: booking.selectedBooking!.bookingItemId?.name,
//                       name2: booking.selectedBooking!.photographer!.firstName! +
//                           booking.selectedBooking!.photographer!.lastName!),
//                   CommonWidgets.dateTimeDurationCard(context),
//                   //devider line
//                   Padding(
//                     padding: const EdgeInsets.only(top: 27, bottom: 27),
//                     child: Container(
//                       height: 1,
//                       width: double.infinity,
//                       color: ColorConsts.kBodyTextColor.withOpacity(0.2),
//                     ),
//                   ),
//                   Padding(
//                       padding: const EdgeInsets.only(bottom: 27),
//                       child: CommonWidgets.smallHeading('LOCATION')),
//                   //location text
//                   InkWell(
//                     onTap: () {
//                       if (booking.selectedBooking!.lat != "") {
//                         Navigator.of(context).push(MaterialPageRoute(
//                             builder: (context) => MapViewScreen(
//                                   myLocation: LatLng(
//                                       double.parse(
//                                           booking.selectedBooking!.lat!),
//                                       double.parse(
//                                           booking.selectedBooking!.lng!)),
//                                 )));
//                       }
//                     },
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.start,
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         const Icon(
//                           Icons.location_on_outlined,
//                           size: 20,
//                           color: ColorConsts.kCancelButtonColor,
//                         ),
//                         const SizedBox(width: 10),
//                         SizedBox(
//                           width: MediaQuery.of(context).size.width * 0.8,
//                           child: Text(
//                             booking.selectedBooking!.bookingLocation ??
//                                 'No location provided by the client',
//                             overflow: TextOverflow.ellipsis,
//                             maxLines: 4,
//                             style: const TextStyle(
//                               fontFamily: kFontFamily,
//                               fontSize: 16,
//                               color: ColorConsts.kHeadingsAndLogosColor,
//                               fontWeight: FontWeight.w400,
//                             ),
//                           ),
//                         )
//                       ],
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.only(top: 27, bottom: 27),
//                     child: Container(
//                       height: 1,
//                       width: double.infinity,
//                       color: ColorConsts.kBodyTextColor.withOpacity(0.2),
//                     ),
//                   ),
//                   Padding(
//                       padding: const EdgeInsets.only(bottom: 27),
//                       child: CommonWidgets.smallHeading('DESCRIPTION')),
//                   //description text
//                   Text(
//                     booking.selectedBooking!.about,
//                     style: const TextStyle(
//                       fontFamily: kFontFamily,
//                       fontSize: 16,
//                       color: ColorConsts.kHeadingsAndLogosColor,
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.only(top: 27, bottom: 27),
//                     child: Container(
//                       height: 1,
//                       width: double.infinity,
//                       color: ColorConsts.kBodyTextColor.withOpacity(0.2),
//                     ),
//                   ),

//                   Padding(
//                     padding: const EdgeInsets.only(bottom: 27),
//                     child: CommonWidgets.smallHeading('PAYMENT METHOD'),
//                   ),

//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.start,
//                     children: [
//                       // a little icon and text card for payment method
//                       Container(
//                         padding: const EdgeInsets.symmetric(horizontal: 8),
//                         child: Row(
//                           children: [
//                             Icon(Icons.payments_outlined,
//                                 color: ColorConsts.kAcceptButtonColor
//                                     .withOpacity(0.5)),
//                             const SizedBox(width: 10),
//                             const Text('Cash ',
//                                 style: TextStyle(
//                                   fontFamily: kFontFamily,
//                                   fontSize: 16,
//                                   color: ColorConsts.kHeadingsAndLogosColor,
//                                   fontWeight: FontWeight.w400,
//                                 )),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.only(top: 27, bottom: 27),
//                     child: Container(
//                       height: 1,
//                       width: double.infinity,
//                       color: ColorConsts.kBodyTextColor.withOpacity(0.2),
//                     ),
//                   ),

//                   // statusCard(booking.selectedBooking!.bookingStatus!.name,
//                   // '${statusGuidesUser.firstWhere((element) => element['status'] == booking.selectedBooking!.bookingStatus?.name)['description']}'),

//                   if ((booking.selectedBooking!.bookingStatus!.name !=
//                               'Withdrawn' &&
//                           booking.selectedBooking!.bookingStatus!.name !=
//                               'Cancelled' &&
//                           booking.selectedBooking!.bookingStatus!.name !=
//                               'Confirmed') &&
//                       booking.selectedBooking!.dispute == false)
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Padding(
//                             padding: const EdgeInsets.only(top: 27, bottom: 27),
//                             child: CommonWidgets.smallHeading('ACTIONS')),
//                         actionsUser(
//                             booking.selectedBooking!.bookingStatus!.name,
//                             booking.selectedBooking!.id),
//                       ],
//                     ),

//                   if (booking.selectedBooking!.bookingStatus!.name ==
//                           'Completed' &&
//                       booking.selectedBooking!.dispute == false)
//                     reviewSection('Completed', booking.selectedBooking!.id!,
//                         booking.selectedBooking!.photographer!.id!),
//                   Padding(
//                     padding: const EdgeInsets.only(top: 27, bottom: 27),
//                     child: Container(
//                       height: 1,
//                       width: double.infinity,
//                       color: ColorConsts.kBodyTextColor.withOpacity(0.2),
//                     ),
//                   ),
//                   //if booking is withdrawn or cancelled dont show the deliverables

//                   // Dispute(
//                   // bookingModel: widget.booking,
//                   // ),
//                   const SizedBox(
//                     height: 40,
//                   ),
//                 ],
//               ),
//             );
//           } else {
//             EasyLoading.show(status: 'loading');
//             return SizedBox();
//           }
//         })));
//   }

//   Widget actionsUser(String? bookingStatus, bookingId) {
//     if (bookingStatus == 'Pending') {
//       return SizedBox(
//         width: MediaQuery.of(context).size.width,
//         child: CommonWidgets.actionButton(
//             title: 'Withdraw Booking Request',
//             icon: SvgPicture.asset(
//               'assets/icons/withdraw.svg',
//               height: 20,
//               width: 20,
//               color: ColorConsts.kCancelButtonColor,
//             ),
//             color: ColorConsts.kCancelButtonColor,
//             onPressed: () {
//               setState(() {
//                 Provider.of<BookingP>(context, listen: false)
//                     .selectedBooking!
//                     .bookingStatus!
//                     .name = 'Withdrawn';
//               });
//               Provider.of<BookingP>(context, listen: false)
//                   .updateStatus(bookingId, 'Withdrawn');
//             }),
//       );
//     }

//     if (bookingStatus == 'Delivered') {
//       return deliveredActionButtons(bookingId);
//     }
//     if (bookingStatus == 'Completed') {
//       return viewPhotosandDownload(bookingId);
//     } else {
//       return const SizedBox();
//     }
//   }

//   Widget viewPhotosandDownload(bookingid) => Consumer<PhotoVaultP>(
//         builder: (context, PhotoVaultP photovault, child) {
//           if (photovault.isloading) {
//             return userViewPhotosShimmer(context);
//           }
//           if (photovault.deliverables.isEmpty && !photovault.isloading) {
//             return const Text(
//               'No deliverables found',
//               style: TextStyle(
//                 fontFamily: kFontFamily,
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//               ),
//             );
//           }
//           //if there is no deliverables with this booking id then show empty container
//           if (photovault.deliverables
//               .where((element) => element.booking.id == bookingid)
//               .isEmpty) {
//             return const Text(
//               'There is a error with this booking please contact support',
//               style: TextStyle(
//                 fontFamily: kFontFamily,
//                 fontSize: 16,
//                 color: Colors.red,
//                 fontWeight: FontWeight.w600,
//               ),
//             );
//           } else {
//             return Row(
//               children: [
//                 Expanded(
//                   child: GestureDetector(
//                     onTap: () async {
//                       GoRouter.of(context).push(
//                         '/${AppRoutes.viewPhotosScreen}',
//                       );
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.all(10),
//                       margin: const EdgeInsets.only(right: 10),
//                       decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(
//                               AlignmentConstants.borderRadius),
//                           border: Border.all(
//                               color: ColorConsts.kHighlightColor, width: 0.9)),
//                       child: const Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(Icons.visibility,
//                               color: ColorConsts.kHighlightColor, size: 15),
//                           SizedBox(
//                             width: 10,
//                           ),
//                           Text('View Photos',
//                               style: TextStyle(
//                                 fontFamily: kFontFamily,
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600,
//                               )),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//                 if (photovault.deliverables
//                         .where((element) => element.booking.id == bookingid)
//                         .first
//                         .downloadable ==
//                     true)
//                   Expanded(
//                     child: GestureDetector(
//                       onTap: () async {
//                         var dio = Dio();
//                         var downloadLink = photovault.deliverables
//                             .where((element) => element.booking.id == bookingid)
//                             .first
//                             .downloadLink;
//                         launchUrl(Uri.parse(downloadLink!));
//                         //filename as booking id and current date wit extension of .zip
//                         var fileName =
//                             '${bookingid.toString()}_${DateTime.now().toString()}.zip';
//                         //get external storage directory
//                         var dir = await getTemporaryDirectory();
//                         debugPrint(dir.path);
//                         //create path to save file
//                         var filePath = '${dir.path}/$fileName';
//                         final notificationPush =
//                             FlutterLocalNotificationsPlugin();
//                         //ask for storage permission if not granted already
//                         if (await Permission.storage.request().isGranted) {
//                           //download file
//                           debugPrint(downloadLink);
//                           await dio.download(downloadLink, filePath,
//                               onReceiveProgress: (rec, total) {
//                             //show local notification
//                             final int progress = ((rec / total) * 100).toInt();

//                             notificationPush.show(
//                               0,
//                               'Downloading file',
//                               'Downloaded $progress% (${rec ~/ 1024}KB / ${total ~/ 1024}KB)',
//                               NotificationDetails(
//                                 android: AndroidNotificationDetails(
//                                   'channel id',
//                                   'channel NAME',
//                                   priority: Priority.high,
//                                   importance: Importance.min,
//                                   ongoing: true,
//                                   //show progress bar
//                                   showProgress: true,
//                                   progress: progress,
//                                   maxProgress: 100,
//                                 ),
//                               ),
//                             );
//                             if (progress == 100) {
//                               //dismiss notification when download is complete
//                               notificationPush.cancel(0);
//                               //send notification to user for download complete
//                               notificationPush.show(
//                                 0,
//                                 'Download complete',
//                                 'Downloaded $progress% (${rec ~/ 1024}KB / ${total ~/ 1024}KB)',
//                                 NotificationDetails(
//                                   android: AndroidNotificationDetails(
//                                     'channel id',
//                                     'channel NAME',
//                                     priority: Priority.high,
//                                     importance: Importance.max,
//                                     ongoing: false,
//                                     //show progress bar
//                                     showProgress: false,
//                                     progress: progress,
//                                     maxProgress: 100,
//                                   ),
//                                 ),
//                               );
//                             }
//                           });
//                           //move file to downloads folder
//                         } else {
//                           //if permission is not granted
//                           print('Permission not granted');
//                         }
//                       },
//                       child: Container(
//                         padding: const EdgeInsets.all(10),
//                         decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(
//                                 AlignmentConstants.borderRadius),
//                             border: Border.all(
//                                 color: const Color(0xff34C759), width: 0.9)),
//                         child: const Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(Icons.download,
//                                 color: Color(0xff34C759), size: 15),
//                             SizedBox(
//                               width: 10,
//                             ),
//                             Text('Download',
//                                 style: TextStyle(
//                                   fontFamily: kFontFamily,
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w600,
//                                 )),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             );
//           }
//         },
//       );

//   Widget deliveredActionButtons(bookingId) {
//     return Column(
//       children: [
//         viewPhotosandDownload(bookingId),
//         const SizedBox(
//           height: 20,
//         ),
//         buttonCustom(
//           title: 'Complete Photoshoot',
//           onPressed: () {
//             Provider.of<BookingP>(context, listen: false)
//                 .updateStatus(bookingId, 'Completed');
//             setState(() {
//               Provider.of<BookingP>(context, listen: false)
//                   .selectedBooking!
//                   .bookingStatus!
//                   .name = 'Completed';
//             });
//           },
//         ),
//       ],
//     );
//   }

//   reviewSection(String currentStatus, bookingId, photographerId) {
//     // return Consumer<ReviewsProvider>(
//     //   builder: (context, ReviewsProvider reviewsp, child) {
//     //     return FutureBuilder(
//     //       future: reviewsp.fetchReviewsByBookingId(bookingId),
//     //       builder: (context, snapshot) {
//     //         if (snapshot.hasData) {
//     //           if (snapshot.data!.isNotEmpty) {
//     //             return Column(
//     //               children: [
//     //                 reviewCard(snapshot.data![0], true),
//     //                 if (snapshot.data![0].reviewReply != null)
//     //                   Builder(
//     //                     builder: (context) {
//     //                       Review reply = snapshot.data![0];
//     //                       //replace review with reply and rating with photographer rating
//     //                       reply.userId = reply.photographerId;
//     //                       reply.review = reply.reviewReply;
//     //                       reply.rating = reply.photographerRating;

//     //                       return Column(
//     //                         crossAxisAlignment: CrossAxisAlignment.start,
//     //                         children: [
//     //                           CommonWidgets.smallHeading(
//     //                             'PHOTOGRAPHER REVIEW',
//     //                           ),
//     //                           reviewCard(reply, true),
//     //                         ],
//     //                       );
//     //                     },
//     //                   )
//     //               ],
//     //             );
//     //           } else {
//     //             //if review is empty then show add review
//     //             return addRatingFormUser(bookingId, photographerId);
//     //           }
//     //         }
//     //         return reviewLazyLoadin(); //show loading
//     //       },
//     //     );
//     //   },
//     // );
//   }

//   Widget addRatingFormUser(bookingid, photgrapherid) {
//     // return Container(
//     //   width: double.infinity,
//     //   decoration: BoxDecoration(
//     //     borderRadius: BorderRadius.circular(10),
//     //   ),
//     //   margin: const EdgeInsets.only(top: 10),
//     //   padding: const EdgeInsets.symmetric(vertical: 10),
//     //   child: Column(
//     //     mainAxisAlignment: MainAxisAlignment.start,
//     //     crossAxisAlignment: CrossAxisAlignment.start,
//     //     children: [
//     //       //ask user to review the photoshoot
//     //       CommonWidgets.smallHeading(
//     //         'RATE & REVIEW THE CLIENT',
//     //       ),
//     //       const SizedBox(height: 20),
//     //       RatingBar.builder(
//     //         initialRating: 0,
//     //         minRating: 1,
//     //         direction: Axis.horizontal,
//     //         allowHalfRating: true,
//     //         itemCount: 5,
//     //         itemSize: 30,
//     //         unratedColor: const Color(0xffFF9500),
//     //         itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
//     //         itemBuilder: (context, index) => Icon(
//     //           index < ratingSelected
//     //               ? Icons.star_rounded // Use filled star for rated items
//     //               : Icons.star_border_rounded,
//     //           color: const Color(0xffFF9500),
//     //         ),
//     //         onRatingUpdate: (rating) {
//     //           setState(() {
//     //             ratingSelected = int.parse(rating.toString().split('.').first);
//     //           });
//     //         },
//     //       ),
//     //       const SizedBox(height: 20),
//     //       Container(
//     //         child: Form(
//     //           key: formKey,
//     //           child: TextFormField(
//     //             textCapitalization: TextCapitalization.sentences,
//     //             controller: reviewController,
//     //             cursorColor: ColorConsts.kHeadingsAndLogosColor,
//     //             validator: Validators.reviewValidation,
//     //             decoration: InputDecoration(
//     //               hintText: 'Write a review',
//     //               hintStyle: const TextStyle(
//     //                 fontFamily: kFontFamily,
//     //                 fontSize: 16,
//     //                 color: ColorConsts.kBodyTextColor,
//     //                 fontWeight: FontWeight.w600,
//     //               ),
//     //               fillColor: ColorConsts.kCardsColor,
//     //               filled: true,
//     //               border: OutlineInputBorder(
//     //                 borderRadius: BorderRadius.circular(10),
//     //                 borderSide: const BorderSide(
//     //                   color: ColorConsts.kCardsColor,
//     //                 ),
//     //               ),
//     //               enabledBorder: OutlineInputBorder(
//     //                 borderRadius: BorderRadius.circular(10),
//     //                 borderSide: const BorderSide(
//     //                   color: ColorConsts.kCardsColor,
//     //                 ),
//     //               ),
//     //               focusedBorder: OutlineInputBorder(
//     //                 borderRadius: BorderRadius.circular(10),
//     //                 borderSide: const BorderSide(
//     //                   color: ColorConsts.kBodyTextColor,
//     //                 ),
//     //               ),
//     //             ),
//     //             textInputAction: TextInputAction.done,
//     //             maxLines: 5,
//     //             minLines: 3,
//     //           ),
//     //         ),
//     //       ),
//     //       const SizedBox(height: 30),
//     //       buttonCustom(
//     //         title: 'Submit',
//     //         onPressed: () {
//     //           //validate the form
//     //           formKey.currentState!.validate();
//     //           //submit the review
//     //           if (ratingSelected == 0) {
//     //             ScaffoldMessenger.of(context).showSnackBar(
//     //               const SnackBar(
//     //                 content: Text(
//     //                   'Please select a rating',
//     //                   style: TextStyle(
//     //                     fontFamily: kFontFamily,
//     //                     fontSize: 16,
//     //                     fontWeight: FontWeight.w600,
//     //                   ),
//     //                 ),
//     //               ),
//     //             );
//     //             return;
//     //           }
//     //           CreateReview review = CreateReview(
//     //             bookingId: bookingid ?? 0,
//     //             userId: 0,
//     //             photographerId: photgrapherid ?? 0,
//     //             rating: ratingSelected,
//     //             review: reviewController.text,
//     //           );

//     //           Provider.of<ReviewsProvider>(context, listen: false)
//     //               .sendReview(
//     //             review,
//     //           )
//     //               .then((value) {
//     //             if (value == 201) {
//     //               //show a snackbar

//     //               Provider.of<ReviewsProvider>(context, listen: false)
//     //                   .refreshReviews();

//     //               setState(() {
//     //                 Provider.of<BookingP>(context, listen: false)
//     //                     .selectedBooking!
//     //                     .bookingStatus!
//     //                     .name = 'Completed';
//     //               });
//     //               EasyLoading.dismiss();
//     //               //clear the form
//     //               reviewController.clear();
//     //             } else {
//     //               //show a snackbar
//     //             }
//     //           });
//     //         },
//     //       ),

//     //       //
//     //     ],
//     //   ),
//     // );

//     return Container();
//   }

//   Widget shootDetailPhotographer({onPressed}) {
//     return Scaffold(
//         //app bar simpleno text
//         appBar: AppBar(
//           title: const Text(''),
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           leading: Padding(
//               padding: const EdgeInsets.only(left: 10),
//               child: IconButton(
//                   icon: const Icon(Icons.arrow_back_ios),
//                   onPressed: () {
//                     GoRouter.of(context).pop();
//                   })),
//         ),
//         body: SingleChildScrollView(child:
//             Consumer<BookingP>(builder: (context, BookingP booking, child) {
//           if (booking.isLoading == false) {
//             EasyLoading.dismiss();
//             return Container(
//               width: MediaQuery.of(context).size.width,
//               margin: const EdgeInsets.only(
//                 left: AlignmentConstants.horizontalPadding,
//                 right: AlignmentConstants.horizontalPadding,
//               ),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   error != null
//                       ? Container(
//                           padding: const EdgeInsets.only(bottom: 10),
//                           child: InfoWidget(
//                             content: error!,
//                             type: isError == true
//                                 ? AppString.error
//                                 : AppString.success,
//                           ),
//                         )
//                       : const SizedBox.shrink(),
//                   //booking details card
//                   CommonWidgets.topCard(
//                       profilePicture:
//                           booking.selectedBooking!.user!.profilePhoto,
//                       name: booking.selectedBooking!.bookingItemId?.name,
//                       name2: booking.selectedBooking!.user!.firstName! +
//                           booking.selectedBooking!.user!.lastName!),
//                   CommonWidgets.dateTimeDurationCard(context),
//                   //devider line
//                   Padding(
//                     padding: const EdgeInsets.only(top: 27, bottom: 27),
//                     child: Container(
//                       height: 1,
//                       width: double.infinity,
//                       color: ColorConsts.kBodyTextColor.withOpacity(0.2),
//                     ),
//                   ),
//                   Padding(
//                       padding: const EdgeInsets.only(bottom: 27),
//                       child: CommonWidgets.smallHeading('LOCATION')),
//                   //location text
//                   InkWell(
//                     onTap: () {
//                       Navigator.of(context).push(MaterialPageRoute(
//                           builder: (context) => MapViewScreen(
//                                 myLocation: LatLng(
//                                     double.parse(booking.selectedBooking!.lat!),
//                                     double.parse(
//                                         booking.selectedBooking!.lng!)),
//                               )));
//                     },
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.start,
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         const Icon(
//                           Icons.location_on_outlined,
//                           size: 20,
//                           color: ColorConsts.kCancelButtonColor,
//                         ),
//                         const SizedBox(width: 10),
//                         SizedBox(
//                           width: MediaQuery.of(context).size.width * 0.8,
//                           child: Text(
//                             booking.selectedBooking!.bookingLocation ??
//                                 'No location provided by the client',
//                             overflow: TextOverflow.ellipsis,
//                             maxLines: 4,
//                             style: const TextStyle(
//                               fontFamily: kFontFamily,
//                               fontSize: 16,
//                               color: ColorConsts.kHeadingsAndLogosColor,
//                               fontWeight: FontWeight.w400,
//                             ),
//                           ),
//                         )
//                       ],
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.only(top: 27, bottom: 27),
//                     child: Container(
//                       height: 1,
//                       width: double.infinity,
//                       color: ColorConsts.kBodyTextColor.withOpacity(0.2),
//                     ),
//                   ),
//                   Padding(
//                       padding: const EdgeInsets.only(bottom: 27),
//                       child: CommonWidgets.smallHeading('DESCRIPTION')),
//                   //description text
//                   Text(
//                     booking.selectedBooking!.about,
//                     style: const TextStyle(
//                       fontFamily: kFontFamily,
//                       fontSize: 16,
//                       color: ColorConsts.kHeadingsAndLogosColor,
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.only(top: 27, bottom: 27),
//                     child: Container(
//                       height: 1,
//                       width: double.infinity,
//                       color: ColorConsts.kBodyTextColor.withOpacity(0.2),
//                     ),
//                   ),

//                   Padding(
//                     padding: const EdgeInsets.only(bottom: 27),
//                     child: CommonWidgets.smallHeading('PAYMENT METHOD'),
//                   ),

//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.start,
//                     children: [
//                       // a little icon and text card for payment method
//                       Container(
//                         padding: const EdgeInsets.symmetric(horizontal: 8),
//                         child: Row(
//                           children: [
//                             Icon(Icons.payments_outlined,
//                                 color: ColorConsts.kAcceptButtonColor
//                                     .withOpacity(0.5)),
//                             const SizedBox(width: 10),
//                             const Text('Cash ',
//                                 style: TextStyle(
//                                   fontFamily: kFontFamily,
//                                   fontSize: 16,
//                                   color: ColorConsts.kHeadingsAndLogosColor,
//                                   fontWeight: FontWeight.w400,
//                                 )),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.only(top: 27, bottom: 27),
//                     child: Container(
//                       height: 1,
//                       width: double.infinity,
//                       color: ColorConsts.kBodyTextColor.withOpacity(0.2),
//                     ),
//                   ),

//                   // statusCard(booking.selectedBooking!.bookingStatus!.name,
//                   // '${statusGuidesPhotographer.firstWhere((element) => element['status'] == booking.selectedBooking!.bookingStatus!.name)['description']}'),

//                   if ((booking.selectedBooking!.bookingStatus!.name !=
//                               'Withdrawn' &&
//                           booking.selectedBooking!.bookingStatus!.name !=
//                               'Cancelled') &&
//                       booking.selectedBooking!.dispute != true)
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Padding(
//                             padding: const EdgeInsets.only(top: 27, bottom: 27),
//                             child: CommonWidgets.smallHeading('ACTIONS')),
//                         actions(booking.selectedBooking!.bookingStatus!.name,
//                             booking.selectedBooking!.id!),
//                       ],
//                     ),

//                   if (booking.selectedBooking!.bookingStatus!.name ==
//                           'Completed' &&
//                       booking.selectedBooking!.dispute == false)
//                     //   reviewSectionPhotographer(
//                     //       'Completed', booking.selectedBooking!.id!),
//                     // const SizedBox(height: 20),
//                     //if booking is withdrawn or cancelled dont show the deliverables

//                     // Dispute(),
//                     const SizedBox(
//                       height: 40,
//                     ),
//                 ],
//               ),
//             );
//           } else {
//             EasyLoading.show(status: 'loading');
//             return SizedBox();
//           }
//         })));
//   }

//   Widget actions(String? bookingStatus, int bookingId) {
//     if (bookingStatus == 'Pending') {
//       return SizedBox(
//         width: MediaQuery.of(context).size.width,
//         child: Row(
//           children: [
//             Expanded(
//               child: CommonWidgets.actionButton(
//                   title: 'Accept',
//                   icon: const Icon(Icons.check_circle_outline,
//                       color: ColorConsts.kAcceptButtonColor),
//                   color: ColorConsts.kAcceptButtonColor,
//                   onPressed: () async {
//                     EasyLoading.show(status: 'Confirming your booking...');
//                     int status =
//                         await Provider.of<BookingP>(context, listen: false)
//                             .updateStatus(bookingId, 'Confirmed');

//                     if (status == 200) {
//                       EasyLoading.showSuccess('Booking confirmed');
//                       setState(() {
//                         Provider.of<BookingP>(context, listen: false)
//                             .selectedBooking!
//                             .bookingStatus!
//                             .name = 'Confirmed';
//                         bookingStatus = 'Confirmed';
//                       });
//                       // Provider.of<PhotoVaultP>(context, listen: false)
//                       //     .getDeliverables(bookingId);

//                       //add the event to the calendar
//                     } else if (status == 406) {
//                       EasyLoading.dismiss();

//                       setState(() {
//                         isError = true;
//                         error =
//                             'You have already confirmed a booking at this time and slot';
//                       });
//                     } else {
//                       EasyLoading.showError('Failed to update status');
//                     }
//                   }),
//             ),
//             const SizedBox(width: 10),
//             Expanded(
//               child: CommonWidgets.actionButton(
//                   title: 'Cancel',
//                   icon: const Icon(Icons.cancel_outlined,
//                       color: ColorConsts.kCancelButtonColor),
//                   color: ColorConsts.kCancelButtonColor,
//                   onPressed: () async {
//                     EasyLoading.show(status: 'Cancelling your booking...');

//                     int status =
//                         await Provider.of<BookingP>(context, listen: false)
//                             .updateStatus(bookingId, 'Cancelled');
//                     if (status == 200) {
//                       EasyLoading.dismiss();

//                       setState(() {
//                         Provider.of<BookingP>(context, listen: false)
//                             .selectedBooking!
//                             .bookingStatus!
//                             .name = 'Cancelled';

//                         bookingStatus = 'Cancelled';
//                       });
//                       // Provider.of<PhotoVaultP>(context, listen: false)
//                       //     .getDeliverables(bookingId);

//                       //add the event to the calendar
//                     } else if (status == 406) {
//                       EasyLoading.dismiss();

//                       setState(() {
//                         isError = true;
//                         error =
//                             'You have already confirmed a booking at this time and slot';
//                       });
//                     } else {
//                       EasyLoading.showError('Failed to update status');
//                     }
//                   }),
//             )
//           ],
//         ),
//       );
//     }
//     if (bookingStatus == 'Confirmed') {
//       return Column(
//         children: [
//           uploadPhotosButton(bookingStatus, bookingId),
//           const SizedBox(
//             height: 10,
//           ),
//           deliverPhotos(bookingId)
//         ],
//       );
//     }
//     if (bookingStatus == 'Delivered') {
//       return Column(
//         children: [
//           uploadPhotosButton(bookingStatus, bookingId),
//         ],
//       );
//     }
//     if (bookingStatus == 'Completed') {
//       return SizedBox(
//           width: MediaQuery.of(context).size.width,
//           child: uploadPhotosButton(bookingStatus, bookingId));
//     } else {
//       return const SizedBox();
//     }
//   }

//   Widget uploadPhotosButton(bookingStatus, bookingId) =>
//       Consumer<PhotoVaultP>(builder: (
//         context,
//         PhotoVaultP photovault,
//         child,
//       ) {
//         if (photovault.isloading) {
//           return uploadButtonShimmer(context);
//         }
//         if (photovault.deliverables.isEmpty) {
//           return const Text(
//             'No deliverables found',
//             style: TextStyle(
//               fontFamily: kFontFamily,
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//             ),
//           );
//         }
//         if (photovault.deliverables
//             .where((element) => element.booking.id == bookingId)
//             .isEmpty) {
//           return SizedBox(
//             width: MediaQuery.of(context).size.width,
//             //show an error message
//             child: const Text(
//               'There is a error with this booking please contact support',
//               style: TextStyle(
//                 fontFamily: kFontFamily,
//                 fontSize: 16,
//                 color: Colors.red,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           );
//         } else {
//           return FutureBuilder(
//               future: photovault.getFiles(bookingId),
//               builder: (context, snapshot) {
//                 return SizedBox(
//                   width: MediaQuery.of(context).size.width,
//                   child: CommonWidgets.actionButton(
//                       fill: false,
//                       title: bookingStatus != 'Confirmed'
//                           ? 'Edit Photos'
//                           : 'Upload Photos',
//                       icon: SvgPicture.asset(
//                         'assets/icons/upload.svg',
//                         height: 20,
//                         fit: BoxFit.fitWidth,
//                         allowDrawingOutsideViewBox: true,
//                       ),
//                       color: ColorConsts.kHighlightColor,
//                       onPressed: () {
//                         GoRouter.of(context).push(
//                             '/${'/${AppRoutes.uploadPhotosScreen}'}',
//                             extra: {
//                               "bookingStatus": bookingStatus,
//                               "folderName": photovault.folderName!.folder ?? '',
//                               "bookingId": int.parse(
//                                   photovault.folderName!.folder!.split('/')[1])
//                             });
//                       }),
//                 );
//               });
//         }
//       });

//   Widget deliverPhotos(bookingId) {
//     var jobs = Provider.of<FileUploadProvider>(context, listen: false).jobs;
//     bool isUploading = false;
//     if (jobs.isNotEmpty) {
//       Job? job = jobs.firstWhereOrNull((a) => a.bookingId == bookingId);
//       isUploading = job != null ? job.uploading : false;
//     }
//     return SizedBox(
//       width: MediaQuery.of(context).size.width,
//       child: CommonWidgets.actionButton(
//           title: 'Deliver Photos',
//           icon: SvgPicture.asset(
//             'assets/icons/deliver.svg',
//             height: 20,
//             fit: BoxFit.fitWidth,
//             allowDrawingOutsideViewBox: true,
//           ),
//           color: Colors.green.withOpacity(0.8),
//           onPressed: isUploading == true
//               ? () {}
//               : () {
//                   EasyLoading.show(status: 'Please wait...');
//                   Provider.of<PhotoVaultP>(context, listen: false)
//                       .getDownloadLink(bookingId)
//                       .then((value) => {
//                             Provider.of<BookingP>(context, listen: false)
//                                 .updateStatus(bookingId, 'Delivered')
//                                 .then((value) => {
//                                       if (value == 400)
//                                         {
//                                           EasyLoading.dismiss(),
//                                           setState(() {
//                                             isError = true;
//                                             error =
//                                                 'Please upload images before marking the job as done';
//                                           })
//                                         }
//                                       else
//                                         {
//                                           // Provider.of<PhotoVaultP>(context,
//                                           //         listen: false)
//                                           //     .getDeliverables(bookingId),
//                                           setState(() {
//                                             isError = false;
//                                             error = null;
//                                             Provider.of<BookingP>(context,
//                                                     listen: false)
//                                                 .selectedBooking!
//                                                 .bookingStatus!
//                                                 .name = 'Delivered';
//                                           }),
//                                           EasyLoading.dismiss(),
//                                         }
//                                     })
//                           });
//                 }),
//     );
//   }

//   // Consumer<ReviewsProvider> reviewSectionPhotographer(
//   //     String currentStatus, bookingId) {
//   //   return Consumer<ReviewsProvider>(
//   //     builder: (context, ReviewsProvider reviewsp, child) {
//   //       return FutureBuilder(
//   //         future: reviewsp.fetchReviewsByBookingId(bookingId),
//   //         builder: (context, snapshot) {
//   //           if (!snapshot.hasData) {
//   //             return Container();
//   //           }
//   //           if (snapshot.hasData) {
//   //             if (snapshot.data!.isNotEmpty) {
//   //               if (snapshot.data![0].reviewReply == null) {
//   //                 return addRatingFormPhotographer(snapshot.data![0].id);
//   //               } else {
//   //                 return Column(
//   //                     crossAxisAlignment: CrossAxisAlignment.start,
//   //                     children: [
//   //                       const SizedBox(
//   //                         height: 20,
//   //                       ),
//   //                       CommonWidgets.smallHeading('CLIENT REVIEW'),
//   //                       reviewCard(snapshot.data![0], true),
//   //                       if (snapshot.data![0].reviewReply != null)
//   //                         Builder(builder: (context) {
//   //                           Review reply = snapshot.data![0];
//   //                           //replace review with reply and rating with photographer rating
//   //                           reply.userId = reply.photographerId;
//   //                           reply.review = reply.reviewReply;
//   //                           reply.rating = reply.photographerRating;
//   //                           //

//   //                           return Column(
//   //                             crossAxisAlignment: CrossAxisAlignment.start,
//   //                             children: [
//   //                               CommonWidgets.smallHeading('YOUR REPLY'),
//   //                               reviewCard(reply, true),
//   //                             ],
//   //                           );
//   //                         })
//   //                     ]);
//   //               }
//   //             } else {
//   //               return Container();
//   //             }
//   //           } else {
//   //             return reviewLazyLoadin();
//   //           }
//   //         },
//   //       );
//   //     },
//   //   );
//   // }

//   Widget addRatingFormPhotographer(int? id) {
//     return Container(
//       width: double.infinity,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(10),
//       ),
//       margin: const EdgeInsets.only(top: 10),
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           //ask user to review the photoshoot
//           CommonWidgets.smallHeading(
//             'RATE & REVIEW THE CLIENT',
//           ),
//           const SizedBox(height: 20),
//           RatingBar.builder(
//             initialRating: 0,
//             minRating: 1,
//             direction: Axis.horizontal,
//             allowHalfRating: true,
//             itemCount: 5,
//             itemSize: 30,
//             unratedColor: const Color(0xffFF9500),
//             itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
//             itemBuilder: (context, index) => Icon(
//               index < ratingSelected
//                   ? Icons.star_rounded // Use filled star for rated items
//                   : Icons.star_border_rounded,
//               color: const Color(0xffFF9500),
//             ),
//             onRatingUpdate: (rating) {
//               setState(() {
//                 ratingSelected = int.parse(rating.toString().split('.').first);
//               });
//             },
//           ),
//           const SizedBox(height: 20),
//           Form(
//             key: formKey,
//             child: TextFormField(
//               textCapitalization: TextCapitalization.sentences,
//               controller: reviewController,
//               cursorColor: ColorConsts.kHeadingsAndLogosColor,
//               validator: Validators.reviewValidation,
//               decoration: InputDecoration(
//                 hintText: 'Write a review',
//                 hintStyle: const TextStyle(
//                   fontFamily: kFontFamily,
//                   fontSize: 16,
//                   color: ColorConsts.kBodyTextColor,
//                   fontWeight: FontWeight.w600,
//                 ),
//                 fillColor: ColorConsts.kCardsColor,
//                 filled: true,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(10),
//                   borderSide: const BorderSide(
//                     color: ColorConsts.kCardsColor,
//                   ),
//                 ),
//                 enabledBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(10),
//                   borderSide: const BorderSide(
//                     color: ColorConsts.kCardsColor,
//                   ),
//                 ),
//                 focusedBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(10),
//                   borderSide: const BorderSide(
//                     color: ColorConsts.kBodyTextColor,
//                   ),
//                 ),
//               ),
//               textInputAction: TextInputAction.done,
//               maxLines: 5,
//               minLines: 3,
//             ),
//           ),
//           const SizedBox(height: 30),
//           buttonCustom(
//             title: 'Submit',
//             onPressed: () {
//               //validate the form
//               formKey.currentState!.validate();
//               //submit the review
//               if (ratingSelected == 0) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content: Text(
//                       'Please select a rating',
//                       style: TextStyle(
//                         fontFamily: kFontFamily,
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 );
//                 return;
//               }

//               Provider.of<ReviewsProvider>(context, listen: false)
//                   .replyReview(
//                 id!,
//                 reviewController.text,
//                 ratingSelected,
//               )
//                   .then((value) {
//                 if (value == 200) {
//                   //show a snackbar
//                   setState(() {
//                     error = 'Review added Successfully';
//                     isError = false;
//                   });
//                   Provider.of<ReviewsProvider>(context, listen: false)
//                       .refreshReviews();
//                   //clear the form
//                   reviewController.clear();
//                 } else {
//                   //show a snackbar
//                   setState(() {
//                     error = 'Failed to add review';
//                     isError = true;
//                   });
//                 }
//               });
//             },
//           ),
// //
//         ],
//       ),
//     );
//   }
// }
