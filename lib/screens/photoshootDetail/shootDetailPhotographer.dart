// import 'package:flutter/material.dart';
// import 'package:flutter_easyloading/flutter_easyloading.dart';
// import 'package:flutter_rating_bar/flutter_rating_bar.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:get/get.dart';
// import 'package:go_router/go_router.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:nyoko/Utils/common_functions.dart';
// import 'package:nyoko/Utils/consts/alignment_consts.dart';
// import 'package:nyoko/Utils/consts/color_consts.dart';
// import 'package:nyoko/Utils/consts/consts.dart';
// import 'package:nyoko/Utils/consts/photoshoot_detail_action_text.dart';
// import 'package:nyoko/Utils/validators.dart';
// import 'package:nyoko/models/photogapherProfile.dart';
// import 'package:nyoko/providers/bookings.dart';
// import 'package:nyoko/providers/photovault.dart';
// import 'package:nyoko/providers/reviewsp.dart';
// import 'package:nyoko/providers/upload.dart';
// import 'package:nyoko/screens/auth/widgets/button.dart';
// import 'package:nyoko/screens/bookings/widgets/dispute.dart';
// import 'package:nyoko/screens/photoshootDetail/widgets/%20button.dart';
// import 'package:nyoko/screens/photoshootDetail/widgets/map-view-screen.dart';
// import 'package:nyoko/screens/photoshootDetail/widgets/reused-widgets.dart';
// import 'package:nyoko/screens/photoshootDetail/widgets/statusCard.dart';
// import 'package:nyoko/screens/photovault/upload2.dart';
// import 'package:nyoko/screens/photovault/viewPhotos.dart';
// import 'package:nyoko/screens/reviews/widgets/reviewCard.dart';
// import 'package:nyoko/widgets/infowidget.dart';
// import 'package:provider/provider.dart';
// import 'package:nyoko/common.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:shimmer/shimmer.dart';
// import 'package:url_launcher/url_launcher.dart';

// class ShootDetailPhotographer extends StatefulWidget {
//   ShootDetailPhotographer({super.key, required this.onPressed});
//   Function() onPressed;

//   @override
//   State<ShootDetailPhotographer> createState() =>
//       _ShootDetailPhotographerState();
// }

// class _ShootDetailPhotographerState extends State<ShootDetailPhotographer> {
//   String? error;
//   bool? isError;
//   int ratingSelected = 0;
//   final formKey = GlobalKey<FormState>();
//   final TextEditingController reviewController = TextEditingController();
//   FileUploadProvider uploadProvider = FileUploadProvider();
//   @override
//   Widget build(BuildContext context) {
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
//                             type: isError == true ? 'error' : 'success',
//                           ),
//                         )
//                       : const SizedBox.shrink(),
//                   //booking details card
//                   topCard(
//                       profilePicture:
//                           booking.selectedBooking!.user!.profilePhoto,
//                       name: booking.selectedBooking!.bookingItemId?.name,
//                       name2: booking.selectedBooking!.user!.firstName! +
//                           booking.selectedBooking!.user!.lastName!),
//                   dateTimeDurationCard(
//                       date:
//                           '${monthNameShort(booking.selectedBooking!.startDate.month)} ${booking.selectedBooking!.startDate.day}',
//                       time: CommonFunctions.formatTime(
//                           booking.selectedBooking!.startDate.hour,
//                           booking.selectedBooking!.startDate.minute),
//                       duration:
//                           '${(booking.selectedBooking!.startDate.difference(booking.selectedBooking!.endDate).inHours * -1)} ${booking.selectedBooking!.startDate.difference(booking.selectedBooking!.endDate).inHours * -1 == 1 ? 'hour' : 'hours'}',
//                       context),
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
//                       child: smallHeading('LOCATION')),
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
//                       child: smallHeading('DESCRIPTION')),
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
//                     child: smallHeading('PAYMENT METHOD'),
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

//                   statusCard(booking.selectedBooking!.bookingStatus!.name,
//                       '${statusGuidesPhotographer.firstWhere((element) => element['status'] == booking.selectedBooking!.bookingStatus!.name)['description']}'),
//                   if ((booking.selectedBooking!.bookingStatus!.name !=
//                               'Withdrawn' &&
//                           booking.selectedBooking!.bookingStatus!.name !=
//                               'Cancelled') &&
//                       booking.selectedBooking!.dispute == false)
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Padding(
//                             padding: const EdgeInsets.only(top: 27, bottom: 27),
//                             child: smallHeading('ACTIONS')),
//                         actions(booking.selectedBooking!.bookingStatus!.name,
//                             booking.selectedBooking!.id!),
//                       ],
//                     ),

//                   if (booking.selectedBooking!.bookingStatus!.name ==
//                           'Completed' &&
//                       booking.selectedBooking!.dispute == false)
//                     reviewSection('Completed', booking.selectedBooking!.id!),
//                   const SizedBox(height: 20),
//                   //if booking is withdrawn or cancelled dont show the deliverables

//                   Dispute(),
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

//   Widget actions(String? bookingStatus, int bookingId) {
//     if (bookingStatus == 'Pending') {
//       return SizedBox(
//         width: MediaQuery.of(context).size.width,
//         child: Row(
//           children: [
//             Expanded(
//               child: actionButton(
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
//                       Provider.of<PhotoVaultP>(context, listen: false)
//                           .getDeliverables(bookingId);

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
//               child: actionButton(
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
//                       Provider.of<PhotoVaultP>(context, listen: false)
//                           .getDeliverables(bookingId);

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
//                   child: actionButton(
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
//                         GoRouter.of(context)
//                             .push('/${UploadManagerScreen.routeName}', extra: {
//                           "bookingStatus": bookingStatus,
//                           "folderName": photovault.folderName!.folder ?? '',
//                           "bookingId": int.parse(
//                               photovault.folderName!.folder!.split('/')[1])
//                         });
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
//       child: actionButton(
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
//                                           Provider.of<PhotoVaultP>(context,
//                                                   listen: false)
//                                               .getDeliverables(bookingId),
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

//   Consumer<ReviewsProvider> reviewSection(String currentStatus, bookingId) {
//     return Consumer<ReviewsProvider>(
//       builder: (context, ReviewsProvider reviewsp, child) {
//         return FutureBuilder(
//           future: reviewsp.fetchReviewsByBookingId(bookingId),
//           builder: (context, snapshot) {
//             if (!snapshot.hasData) {
//               return Container();
//             }
//             if (snapshot.hasData) {
//               if (snapshot.data!.isNotEmpty) {
//                 if (snapshot.data![0].reviewReply == null) {
//                   return addRatingForm(snapshot.data![0].id);
//                 } else {
//                   return Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const SizedBox(
//                           height: 20,
//                         ),
//                         smallHeading('CLIENT REVIEW'),
//                         reviewCard(snapshot.data![0]),
//                         if (snapshot.data![0].reviewReply != null)
//                           Builder(builder: (context) {
//                             Review reply = snapshot.data![0];
//                             //replace review with reply and rating with photographer rating
//                             reply.userId = reply.photographerId;
//                             reply.review = reply.reviewReply;
//                             reply.rating = reply.photographerRating;
//                             //

//                             return Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 smallHeading('YOUR REPLY'),
//                                 reviewCard(reply),
//                               ],
//                             );
//                           })
//                       ]);
//                 }
//               } else {
//                 return Container();
//               }
//             } else {
//               return reviewLazyLoadin();
//             }
//           },
//         );
//       },
//     );
//   }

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
//           smallHeading(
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
