import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/reviews/reviews-controller.dart';
import 'package:nyoko/bookings/reviews/widgets/reviewCard.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/screens/photoshootDetail/widgets/reused-widgets.dart';
import 'package:nyoko/screens/widgets/button.dart';

class addReviewScreen extends StatelessWidget {
  addReviewScreen({super.key});
  PhotoshootController photoshootController = Get.find();
  ReviewsController reviewsController = Get.put(ReviewsController());
  @override
  Widget build(BuildContext context) {
    return photoshootController.isPhotographer
        ? reviewSectionPhotographer(
            'Completed', photoshootController.selectedBooking!.value.id!)
        : reviewSectionUser(
            'Completed',
            photoshootController.selectedBooking!.value.id!,
            photoshootController.selectedBooking!.value.photographer!.id!);
  }

  Widget reviewSectionUser(String currentStatus, bookingId, photographerId) {
    return FutureBuilder(
      future: reviewsController.fetchReviewsByBookingId(bookingId),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          if (snapshot.data!.isNotEmpty) {
            return Column(
              children: [
                SizedBox(
                  height: 20,
                ),
                reviewCard(snapshot.data![0], true),
                if (snapshot.data![0].reviewReply != null)
                  Builder(
                    builder: (context) {
                      Review reply = snapshot.data![0];
                      //replace review with reply and rating with photographer rating
                      reply.userId = reply.photographerId;
                      reply.review = reply.reviewReply;
                      reply.rating = reply.photographerRating;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CommonWidgets.smallHeading(
                            'PHOTOGRAPHER REVIEW',
                          ),
                          reviewCard(reply, true),
                        ],
                      );
                    },
                  )
              ],
            );
          } else {
            //if review is empty then show add review
            return addRatingFormUser(bookingId, photographerId, context);
          }
        }
        return reviewLazyLoadin(); //show loading
      },
    );
  }

  Widget reviewSectionPhotographer(String currentStatus, bookingId) {
    PhotoshootController photoshootController = Get.find();
    ReviewsController reviewController = Get.put(ReviewsController());
    if (photoshootController.selectedBooking!.value.bookingStatus!.name ==
            'Completed' &&
        photoshootController.selectedBooking!.value.dispute == false) {
      return FutureBuilder(
        future: reviewController.fetchReviewsByBookingId(bookingId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Container();
          }
          if (snapshot.hasData) {
            if (snapshot.data!.isNotEmpty) {
              if (snapshot.data![0].reviewReply == null) {
                return addRatingFormPhotographer(snapshot.data![0].id);
              } else {
                return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        height: 20,
                      ),
                      CommonWidgets.smallHeading('CLIENT REVIEW'),
                      reviewCard(snapshot.data![0], true),
                      if (snapshot.data![0].reviewReply != null)
                        Builder(builder: (context) {
                          Review reply = snapshot.data![0];
                          //replace review with reply and rating with photographer rating
                          reply.userId = reply.photographerId;
                          reply.review = reply.reviewReply;
                          reply.rating = reply.photographerRating;
                          //

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CommonWidgets.smallHeading('YOUR REPLY'),
                              reviewCard(reply, true),
                            ],
                          );
                        })
                    ]);
              }
            } else {
              return Container();
            }
          } else {
            return reviewLazyLoadin();
          }
        },
      );
    } else {
      return SizedBox();
    }
  }

  Widget addRatingFormUser(bookingid, photgrapherid, context) {
    BookingDetailController bookingDetailController = Get.find();
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
      ),
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //ask user to review the photoshoot
          CommonWidgets.smallHeading(
            'RATE & REVIEW THE CLIENT',
          ),
          const SizedBox(height: 20),
          RatingBar.builder(
              initialRating: 0,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: true,
              itemCount: 5,
              itemSize: 30,
              unratedColor: const Color(0xffFF9500),
              itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
              itemBuilder: (context, index) => Icon(
                    index < bookingDetailController.ratingSelected.value
                        ? Icons.star_rounded // Use filled star for rated items
                        : Icons.star_border_rounded,
                    color: const Color(0xffFF9500),
                  ),
              onRatingUpdate: bookingDetailController.onRatingUpdate),
          const SizedBox(height: 20),
          Container(
            child: TextFormField(
              textCapitalization: TextCapitalization.sentences,
              controller: bookingDetailController.reviewController,
              cursorColor: ColorConsts.kHeadingsAndLogosColor,
              validator: Validators.reviewValidation,
              decoration: InputDecoration(
                hintText: 'Write a review',
                hintStyle: const TextStyle(
                  fontFamily: kFontFamily,
                  fontSize: 16,
                  color: ColorConsts.kBodyTextColor,
                  fontWeight: FontWeight.w600,
                ),
                fillColor: ColorConsts.kCardsColor,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: ColorConsts.kCardsColor,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: ColorConsts.kCardsColor,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: ColorConsts.kBodyTextColor,
                  ),
                ),
              ),
              textInputAction: TextInputAction.done,
              maxLines: 5,
              minLines: 3,
            ),
          ),
          const SizedBox(height: 30),
          buttonCustom(
              context: context,
              title: 'Submit',
              onPressed: bookingDetailController.onRatingSubmit),

          //
        ],
      ),
    );
  }

  Widget addRatingFormPhotographer(int? id) {
    return Container();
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
  }
}
