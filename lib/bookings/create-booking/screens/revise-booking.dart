// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:nyoko/Utils/consts/alignment_consts.dart';
// import 'package:nyoko/Utils/consts/app_styles.dart';
// import 'package:nyoko/Utils/reused-widgets/button.dart';
// import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
// import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
// import 'package:nyoko/Utils/text_consts/app_strings.dart';
// import 'package:nyoko/Utils/consts/color_consts.dart';
// import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
// import 'package:nyoko/bookings/create-booking/widgets/timerangepick.dart';
// import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
// import 'package:nyoko/common.dart';
// import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
// import 'package:nyoko/bookings/create-booking/widgets/select-location-screen.dart';

// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:nyoko/models/photogapherProfile.dart';
// import 'package:nyoko/splash/auth_controller.dart';
// import 'package:shimmer/shimmer.dart';

// class ReviseBookingScreen extends StatelessWidget {
//   ReviseBookingScreen(
//       {super.key, required this.bookingModel, required this.chatId});
//   final BookingModel bookingModel;
//   int? chatId;
//   CreateBookingController createBookingController =
//       Get.put(CreateBookingController());

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(),
//       body: SingleChildScrollView(
//           child: reviseBookingForm(bookingModel, context, false, chatId)),
//     );
//   }
// }

// Widget header(BookingModel bookingModel) {
//   bool isPhotographer =
//       bookingModel.photographer!.id == AuthController().getMyId();
//   CreateBookingController createBookingController = Get.find();
//   return Obx(() => Container(
//       padding: const EdgeInsets.only(top: 27, bottom: 20, left: 20, right: 20),
//       child: Row(
//         children: [
//           bookingModel.user!.profilePhoto == ""
//               ? defaultUserIcon(size: 40)
//               : CircleAvatar(
//                   radius: 40,
//                   backgroundImage: isPhotographer
//                       ? NetworkImage(bookingModel.user!.profilePhoto ?? '')
//                       : NetworkImage(
//                           bookingModel.photographer!.profilePhoto ?? ''),
//                 ),
//           const SizedBox(
//             width: 10,
//           ),
//           Flexible(
//             child: createBookingController.selectedPkg!.value.catagoryId != null
//                 ? RichText(
//                     text: TextSpan(
//                       style: const TextStyle(
//                         fontSize: 15,
//                         fontFamily: kFontFamily,
//                         fontWeight: FontWeight.w600,
//                         color: ColorConsts.kHeadingsAndLogosColor,
//                       ),
//                       children: [
//                         const TextSpan(
//                           text: 'Photoshoot with ',
//                           style: TextStyle(
//                             fontSize: 15,
//                             fontFamily: kFontFamily,
//                             fontWeight: FontWeight.w400,
//                             color: ColorConsts.kBodyTextColor,
//                           ),
//                         ),
//                         const TextSpan(
//                           text: '\n',
//                           style: TextStyle(
//                             fontSize: 14,
//                             fontFamily: kFontFamily,
//                             fontWeight: FontWeight.w400,
//                             color: ColorConsts.kBodyTextColor,
//                           ),
//                         ),
//                         TextSpan(
//                           text: isPhotographer
//                               ? '${bookingModel.user!.firstName ?? ''}'
//                                   .capitalize
//                               : '${bookingModel.photographer!.firstName ?? ''}'
//                                   .capitalize,
//                           style: const TextStyle(
//                             fontSize: 15,
//                             fontFamily: kFontFamily,
//                             fontWeight: FontWeight.w600,
//                             color: ColorConsts.kHeadingsAndLogosColor,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : RichText(
//                     text: TextSpan(
//                       text: 'Select a Photoshoot with \n',
//                       style: AppStyles.mediumBody(),
//                       children: [
//                         TextSpan(
//                             text:
//                                 '${bookingModel.photographer!.firstName ?? ''}',
//                             style: AppStyles.mediumSemiBoldBody()),
//                       ],
//                     ),
//                   ),
//           ),
//         ],
//       )));
// }

// Widget reviseBookingForm(BookingModel bookingModel, context, isWeb, chatId) {
//   CreateBookingController createBookingController = Get.find();
//   createBookingController.getCurrency();
//   bool isPhotographer =
//       bookingModel.photographer!.id == AuthController().getMyId();

//   return Obx(() => Column(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           header(bookingModel),
//           if (!isPhotographer)
//             Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//               const Padding(
//                 padding: EdgeInsets.only(left: 20, right: 20, bottom: 27),
//                 child: Divider(
//                   thickness: 1,
//                   color: ColorConsts.kBodyTextColor,
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.only(
//                   left: 20,
//                 ),
//                 child: Text(
//                     'Starting at ${createBookingController.profileController.photographerProfile.value.minPrice}',
//                     style: AppStyles.mediumSemiBoldBody()),
//               ),
//               const SizedBox(height: 10),
//               Padding(
//                 padding: const EdgeInsets.only(
//                   left: 20,
//                   bottom: 27,
//                 ),
//                 child: Row(
//                   children: [
//                     const Icon(
//                       Icons.star_rounded,
//                       color: ColorConsts.kPendingButtonColor,
//                     ),
//                     const SizedBox(width: 5),
//                     Text(
//                         createBookingController.profileController
//                                     .photographerProfile.value.totalRating ==
//                                 null
//                             ? '0.0 (0)'
//                             : '${createBookingController.profileController.photographerProfile.value.totalRating} (${createBookingController.profileController.photographerProfile.value.totalReviews})',
//                         style: AppStyles.smallBodySemiBold(
//                             ColorConsts.kHeadingsAndLogosColor)),
//                   ],
//                 ),
//               )
//             ]),

//           createBookingController.error.value != ""
//               ? Container(
//                   padding:
//                       const EdgeInsets.only(bottom: 10, left: 20, right: 20),
//                   child: InfoWidget(
//                     content: createBookingController.error.value,
//                     type: createBookingController.isError.value == true
//                         ? AppString.error
//                         : AppString.success,
//                   ),
//                 )
//               : const SizedBox.shrink(),
//           Container(
//             margin:
//                 const EdgeInsets.only(top: 10, bottom: 10, left: 20, right: 20),
//             decoration: BoxDecoration(
//               border: Border.all(
//                 color: ColorConsts.kBodyTextColor,
//                 width: 1,
//               ),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 20),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text("DATE", style: AppStyles.h10SemiBold()),
//                                 const Icon(
//                                   Icons.date_range_outlined,
//                                   size: 11,
//                                   color: ColorConsts.kBodyTextColor,
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 10),
//                             Obx(
//                               () => GestureDetector(
//                                 onTap: () => {
//                                   if (createBookingController
//                                       .startDateTime.value
//                                       .isBefore(DateTime.now()))
//                                     {
//                                       createBookingController
//                                           .startDateTime.value = DateTime.now()
//                                     },
//                                   showDatePicker(
//                                       context: context,
//                                       initialDate: createBookingController
//                                           .startDateTime.value,
//                                       firstDate: DateTime.now(),
//                                       lastDate: DateTime(2050),
//                                       initialEntryMode:
//                                           DatePickerEntryMode.calendar,
//                                       builder: (context, child) {
//                                         return child!;
//                                       }).then((value) {
//                                     createBookingController
//                                         .onDateChanged(value!);
//                                   }),
//                                   print('hi'),
//                                 },
//                                 child: Text(
//                                     '${dateTimeConverterWhole(createBookingController.startDateTime.value, round: true, dateOnly: true)} ',
//                                     style: AppStyles.smallBodySemiBold(
//                                       ColorConsts.kHeadingsAndLogosColor,
//                                     )),
//                               ),
//                             )
//                           ],
//                         ),
//                       ),
//                       Container(
//                         margin: const EdgeInsets.symmetric(horizontal: 10),
//                         width: 1,
//                         height: 60,
//                         color: ColorConsts.kBodyTextColor,
//                       ),
//                       Expanded(
//                           child: Padding(
//                         padding: const EdgeInsets.only(top: 10, bottom: 10),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text("TIME", style: AppStyles.h10SemiBold()),
//                                 const Icon(
//                                   Icons.access_time,
//                                   size: 11,
//                                   color: ColorConsts.kBodyTextColor,
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 10),
//                             GestureDetector(
//                                 onTap: () {
//                                   // DateTime(
//                                   //     createBookingController.startDateTime.value.year,
//                                   //     createBookingController
//                                   //         .startDateTime.value.month,
//                                   //     createBookingController.startDateTime.value.day,
//                                   //     0,
//                                   //     00);
//                                   // createBookingController.endDateTime.value = DateTime(
//                                   //     createBookingController.endDateTime.value.year,
//                                   //     createBookingController.endDateTime.value.month,
//                                   //     createBookingController.endDateTime.value.day,
//                                   //     0,
//                                   //     00);
//                                   showDialog(
//                                     useSafeArea: true,
//                                     context: context,
//                                     barrierColor: Colors.black.withOpacity(0.9),
//                                     builder: (context) {
//                                       List<BusyHours> busyHours = [];

//                                       busyHours = createBookingController
//                                               .profileController
//                                               .photographerProfile
//                                               .value
//                                               .busyHours ??
//                                           [];

//                                       List<DateTime> busyHoursList = [];

//                                       for (var i = 0;
//                                           i < busyHours.length;
//                                           i++) {
//                                         DateTime currentStartDateTime =
//                                             busyHours[i].startDateTime;
//                                         DateTime currentEndDateTime =
//                                             busyHours[i].endDateTime;

//                                         // Check if the start date is today
//                                         if (currentStartDateTime.day ==
//                                                 DateTime.now().day &&
//                                             currentStartDateTime.month ==
//                                                 DateTime.now().month &&
//                                             currentStartDateTime.year ==
//                                                 DateTime.now().year) {
//                                           // Check if the current hour has passed
//                                           if (currentStartDateTime
//                                               .isBefore(DateTime.now())) {
//                                             continue; // Skip hours that have passed
//                                           }
//                                         }

//                                         // Add each hour between startDateTime and endDateTime to busyHoursList
//                                         DateTime currentHour =
//                                             currentStartDateTime;
//                                         while (currentHour
//                                                 .isBefore(currentEndDateTime) ||
//                                             currentHour.isAtSameMomentAs(
//                                                 currentEndDateTime)) {
//                                           busyHoursList.add(currentHour);
//                                           currentHour = currentHour
//                                               .add(const Duration(hours: 1));
//                                         }
//                                       }

//                                       // For in between hours and only chose the current day selected
//                                       busyHoursList = busyHoursList
//                                           .where((element) =>
//                                               element.day ==
//                                                   createBookingController
//                                                       .startDateTime
//                                                       .value
//                                                       .day &&
//                                               element.month ==
//                                                   createBookingController
//                                                       .startDateTime
//                                                       .value
//                                                       .month &&
//                                               element.year ==
//                                                   createBookingController
//                                                       .startDateTime.value.year)
//                                           .toList();
//                                       print(
//                                         createBookingController.isToday.value
//                                             ? DateTime.now()
//                                             : createBookingController
//                                                 .startDateTime.value,
//                                       );

//                                       return TimeRangePickCustom(
//                                         isWeb: isWeb,
//                                         busyHours: busyHoursList,
//                                         selectedDate: createBookingController
//                                                 .isToday.value
//                                             ? DateTime.now()
//                                             : createBookingController
//                                                 .startDateTime.value,
//                                         onDateRangeSelected:
//                                             createBookingController
//                                                 .onDateRangeSelected,
//                                       );
//                                     },
//                                   );
//                                 },
//                                 child: Text(
//                                     '${dateTimeConverterWhole(createBookingController.startDateTime.value, timeOnly: true, round: true)} - ${dateTimeConverterWhole(createBookingController.endDateTime.value, timeOnly: true, round: true)}',
//                                     style: AppStyles.smallBodySemiBold(
//                                       ColorConsts.kHeadingsAndLogosColor,
//                                     ))),
//                           ],
//                         ),
//                       )),
//                     ],
//                   ),
//                 ),
//                 const Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 20),
//                   child: Divider(
//                     thickness: 1,
//                     color: ColorConsts.kBodyTextColor,
//                   ),
//                 ),
//                 const SizedBox(height: 15),
//                 //       //PACKAGE
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 20),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         "PACKAGE",
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: ColorConsts.kBodyTextColor,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Obx(() => createBookingController
//                                   .profileController.loading.value ==
//                               true
//                           ? Shimmer.fromColors(
//                               baseColor: Colors.black26,
//                               highlightColor: Colors.grey[300]!,
//                               child: Container(
//                                 width: double.infinity,
//                                 height: 40,
//                                 decoration: const BoxDecoration(
//                                   color: ColorConsts.kCardsColor,
//                                   borderRadius: BorderRadius.all(
//                                     Radius.circular(
//                                         AlignmentConstants.borderRadius),
//                                   ),
//                                 ),
//                               ),
//                             )
//                           : SizedBox(
//                               width: double.infinity,
//                               child: DropdownButtonFormField(
//                                 isExpanded: true,
//                                 dropdownColor:
//                                     ColorConsts.kCardsColor.withOpacity(0.9),
//                                 value: createBookingController
//                                             .selectedPkg!.value.id ==
//                                         null
//                                     ? null
//                                     : createBookingController
//                                         .selectedPkg!.value,
//                                 decoration: const InputDecoration(
//                                   border: InputBorder.none,
//                                 ),
//                                 borderRadius: BorderRadius.circular(6),
//                                 hint: const Text(
//                                   'Select Package',
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     color: ColorConsts.kHeadingsAndLogosColor,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                                 style: const TextStyle(
//                                   fontSize: 16,
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                                 selectedItemBuilder: (context) {
//                                   return createBookingController
//                                       .profileController
//                                       .photographerProfile
//                                       .value
//                                       .bookingItems!
//                                       .map((e) => Text(
//                                             '${e.name} - ${e.price}/hr',
//                                             maxLines: 1,
//                                             style: const TextStyle(
//                                               fontSize: 16,
//                                               color: ColorConsts
//                                                   .kHeadingsAndLogosColor,
//                                               fontWeight: FontWeight.w600,
//                                             ),
//                                           ))
//                                       .toList()
//                                       .reversed
//                                       .toList();
//                                 },
//                                 items: [
//                                   ...createBookingController
//                                           .profileController
//                                           .photographerProfile
//                                           .value
//                                           .bookingItems
//                                           ?.map((e) => DropdownMenuItem(
//                                                 value: e,
//                                                 child: Container(
//                                                   padding:
//                                                       const EdgeInsets.all(12),
//                                                   decoration: BoxDecoration(
//                                                     color:
//                                                         ColorConsts.kCardsColor,
//                                                     borderRadius:
//                                                         BorderRadius.circular(
//                                                             6),
//                                                   ),
//                                                   child: Row(
//                                                     mainAxisAlignment:
//                                                         MainAxisAlignment
//                                                             .spaceBetween,
//                                                     children: [
//                                                       Flexible(
//                                                         child: Text(
//                                                           '  ${e.name}',
//                                                           overflow: TextOverflow
//                                                               .ellipsis,
//                                                         ),
//                                                       ),
//                                                       Text('${e.price}/hr'),
//                                                     ],
//                                                   ),
//                                                 ),
//                                               ))
//                                           .toList()
//                                           .reversed
//                                           .toList() ??
//                                       [],
//                                 ],
//                                 onChanged: (value) {
//                                   createBookingController.selectedPkg!.value =
//                                       value as BookingItem;

//                                   print(createBookingController
//                                       .selectedPkg!.value);
//                                 },
//                               ),
//                             ))
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 15),
//               ],
//             ),
//           ),

//           Container(
//             margin: const EdgeInsets.symmetric(horizontal: 20),
//             width: double.infinity,
//             decoration: BoxDecoration(
//               border: Border.all(
//                 color: ColorConsts.kBodyTextColor,
//                 width: 1,
//               ),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 20),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const SizedBox(height: 10),
//                       Text("LOCATION", style: AppStyles.h10SemiBold()),
//                       const SizedBox(height: 8),
//                       Row(
//                         children: [
//                           const Icon(
//                             Icons.location_on_outlined,
//                             color: ColorConsts.kCancelButtonColor,
//                           ),
//                           const SizedBox(width: 5),
//                           Obx(
//                             () => Expanded(
//                               child: GestureDetector(
//                                 onTap: () {
//                                   if (isWeb) {
//                                     CreateBookingWidgets().onLocationTapWeb(
//                                       context: context,
//                                       myLocation: createBookingController
//                                           .myLocation.value,
//                                       isMapDragged: createBookingController
//                                                   .location.value ==
//                                               ""
//                                           ? true
//                                           : false,
//                                       location: createBookingController
//                                           .location.value,
//                                       onLocationSelected: (value, myLocation) {
//                                         String lat =
//                                             myLocation.latitude.toString();
//                                         String lng =
//                                             myLocation.longitude.toString();
//                                         createBookingController.location.value =
//                                             value;
//                                         createBookingController
//                                                 .myLocation.value =
//                                             LatLng(
//                                                 double.parse(lat.length > 9
//                                                     ? lat.substring(0, 9)
//                                                     : lat),
//                                                 double.parse(lng.length > 9
//                                                     ? lng.substring(0, 9)
//                                                     : lng));
//                                       },
//                                     );
//                                   } else {
//                                     Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                             builder: (context) => MapScreen(
//                                                   myLocation:
//                                                       createBookingController
//                                                           .myLocation.value,
//                                                   isMapDragged:
//                                                       createBookingController
//                                                                   .location
//                                                                   .value ==
//                                                               ""
//                                                           ? true
//                                                           : false,
//                                                   location:
//                                                       createBookingController
//                                                           .location.value,
//                                                   onLocationSelected:
//                                                       (value, myLocation) {
//                                                     String lat = myLocation
//                                                         .latitude
//                                                         .toString();
//                                                     String lng = myLocation
//                                                         .longitude
//                                                         .toString();
//                                                     createBookingController
//                                                         .location.value = value;
//                                                     createBookingController
//                                                             .myLocation.value =
//                                                         LatLng(
//                                                             double.parse(lat
//                                                                         .length >
//                                                                     9
//                                                                 ? lat.substring(
//                                                                     0, 9)
//                                                                 : lat),
//                                                             double.parse(lng
//                                                                         .length >
//                                                                     9
//                                                                 ? lng.substring(
//                                                                     0, 9)
//                                                                 : lng));
//                                                   },
//                                                 )));
//                                   }
//                                 },
//                                 child: Text(
//                                   createBookingController.location.value == ""
//                                       ? 'Select Location'
//                                       : createBookingController.location.value,
//                                   style:
//                                       createBookingController.location.value ==
//                                               ""
//                                           ? AppStyles.smallBodySemiBold(
//                                               ColorConsts.kBodyTextColor)
//                                           : const TextStyle(
//                                               fontSize: 16,
//                                               color: ColorConsts
//                                                   .kHeadingsAndLogosColor,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                 ),
//                               ),
//                             ),
//                           )
//                         ],
//                       ),
//                       const SizedBox(height: 15),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           const SizedBox(
//             height: 10,
//           ),
//           Container(
//             decoration: BoxDecoration(
//               border: Border.all(
//                 color: ColorConsts.kBodyTextColor,
//                 width: 1,
//               ),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             margin: const EdgeInsets.symmetric(
//               horizontal: 20,
//             ),
//             padding: const EdgeInsets.only(top: 12, bottom: 10),
//             width: double.infinity,
//             child: TextFormField(
//                 controller: createBookingController.descriptionController.value,
//                 maxLines: 12,
//                 minLines: 8,
//                 maxLength: 500,
//                 keyboardType: TextInputType.text,
//                 autofocus: false,
//                 onFieldSubmitted: (value) {
//                   FocusScope.of(context).nextFocus();
//                 },
//                 enableSuggestions: false,
//                 cursorColor: ColorConsts.kHeadingsAndLogosColor,
//                 textInputAction: TextInputAction.next,
//                 style: const TextStyle(
//                   fontSize: 15,
//                   fontWeight: FontWeight.w600,
//                   fontFamily: kFontFamily,
//                   color: ColorConsts.kHeadingsAndLogosColor,
//                 ),
//                 decoration: InputDecoration(
//                   labelText: "BOOKING DESCRIPTION",
//                   labelStyle: AppStyles.h10SemiBold(),
//                   floatingLabelStyle: const TextStyle(
//                     color: ColorConsts.kBodyTextColor,
//                     fontWeight: FontWeight.w600,
//                     fontSize: 14.0,
//                   ),
//                   alignLabelWithHint: true,
//                   isDense: true,
//                   contentPadding: const EdgeInsets.only(
//                       left: 20, top: 0, bottom: 10, right: 20),
//                   filled: true,
//                   counterStyle: const TextStyle(
//                     color: ColorConsts.kHeadingsAndLogosColor,
//                     fontFamily: kFontFamily,
//                     fontWeight: FontWeight.w400,
//                     fontSize: 11,
//                   ),
//                   border: InputBorder.none,
//                   enabledBorder: InputBorder.none,
//                   focusedBorder: InputBorder.none,
//                 )),
//           ),

//           SizedBox(
//             height: isWeb ? 20 : 10,
//           ),

//           // // //fourth section payment method
//           Container(
//               margin: const EdgeInsets.symmetric(
//                 horizontal: 20,
//               ),
//               width: isWeb
//                   ? MediaQuery.of(context).size.width * 0.32
//                   : MediaQuery.of(context).size.width,
//               child: isWeb
//                   ? WebbuttonCustom(
//                       color: ColorConsts.kHeadingsAndLogosColor,
//                       title: isPhotographer
//                           ? 'Request a Revision'
//                           : 'Send Revision Request',
//                       onPressed: () {
//                         createBookingController.revise(
//                             context, chatId, isWeb, bookingModel);
//                       },
//                       context: context)
//                   : WebbuttonCustom(
//                       color: ColorConsts.kHeadingsAndLogosColor,
//                       title: isPhotographer
//                           ? 'Request a Revision'
//                           : 'Send Revision Request',
//                       onPressed: () {
//                         createBookingController.revise(
//                             context, chatId, isWeb, bookingModel);
//                       },
//                       context: context)),

//           const Padding(
//             padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 0),
//             child: Divider(
//               thickness: 1,
//               color: ColorConsts.kBodyTextColor,
//             ),
//           ),
//           //fifth section for total price and book now button

//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20),
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Total Price: ',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontFamily: kFontFamily,
//                     fontWeight: FontWeight.w800,
//                   ),
//                 ),
//                 Obx(() => createBookingController.selectedPkg != null &&
//                         createBookingController.currency.value != null
//                     ? FutureBuilder<Map<String, int>>(
//                         future: createBookingController.getTotalPrice(),
//                         builder: (context, snapshot) {
//                           if (snapshot.connectionState ==
//                               ConnectionState.waiting) {
//                             return Text(
//                                 '${createBookingController.currency.value} 0',
//                                 style: AppStyles.bodySemiBold());
//                           } else if (snapshot.hasData) {
//                             return Text(
//                                 '${createBookingController.currency.value} ${snapshot.data?['total']}',
//                                 style: AppStyles.bodySemiBold());
//                           } else {
//                             return Text(
//                                 '${createBookingController.currency.value} 0',
//                                 style: AppStyles.bodySemiBold());
//                           }
//                         },
//                       )
//                     : Text('${createBookingController.currency.value} 0',
//                         style: AppStyles.bodySemiBold()))
//               ],
//             ),
//           ),
//           AlignmentConstants().bottomPaddingConst(context),
//           const SizedBox(height: 40),
//         ],
//       ));
// }
