import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/Utils/consts/photoshoot_detail_action_text.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/providers/upload.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/bookings/map.dart';
import 'package:nyoko/screens/photoshootDetail/widgets/%20button.dart';
import 'package:nyoko/screens/photoshootDetail/widgets/map-view-screen.dart';
import 'package:nyoko/screens/photoshootDetail/widgets/reused-widgets.dart';
import 'package:nyoko/screens/photoshootDetail/widgets/statusCard.dart';
import 'package:nyoko/screens/photovault/viewPhotos.dart';
import 'package:nyoko/screens/reviews/widgets/reviewCard.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';
import 'package:nyoko/common.dart';
import 'package:dio/dio.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nyoko/screens/photovault/upload.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

class ShootDetailPhotographer extends StatefulWidget {
  ShootDetailPhotographer({super.key, this.booking, required this.onPressed});
  BookingModel? booking;
  Function() onPressed;

  @override
  State<ShootDetailPhotographer> createState() =>
      _ShootDetailPhotographerState();
}

class _ShootDetailPhotographerState extends State<ShootDetailPhotographer> {
  String? error;
  bool? isError;
  int ratingSelected = 0;
  final formKey = GlobalKey<FormState>();
  final TextEditingController reviewController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //app bar simpleno text
      appBar: AppBar(
        title: const Text(''),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
            padding: const EdgeInsets.only(left: 10),
            child: IconButton(
                icon: const Icon(Icons.arrow_back_ios),
                onPressed: () {
                  GoRouter.of(context).pop();
                })),
      ),
      body: SingleChildScrollView(
          child: (widget.booking! != null)
              ? Container(
                  width: MediaQuery.of(context).size.width,
                  margin: const EdgeInsets.only(
                    left: AlignmentConstants.horizontalPadding,
                    right: AlignmentConstants.horizontalPadding,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      error != null
                          ? Container(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InfoWidget(
                                content: error!,
                                type: isError == true ? 'error' : 'success',
                              ),
                            )
                          : const SizedBox.shrink(),
                      //booking details card
                      topCard(
                          profilePicture: widget.booking!.user!.profilePhoto,
                          name: widget.booking!.bookingItemId?.name,
                          name2: widget.booking!.user!.firstName! +
                              widget.booking!.user!.lastName!),
                      dateTimeDurationCard(
                          date:
                              '${monthNameShort(widget.booking!.startDate.month)} ${widget.booking!.startDate.day}',
                          time: CommonFunctions.formatTime(
                              widget.booking!.startDate.hour,
                              widget.booking!.startDate.minute),
                          duration:
                              '${(widget.booking!.startDate.difference(widget.booking!.endDate).inHours * -1)} ${widget.booking!.startDate.difference(widget.booking!.endDate).inHours * -1 == 1 ? 'hour' : 'hours'}',
                          context),
                      //devider line
                      Padding(
                        padding: const EdgeInsets.only(top: 27, bottom: 27),
                        child: Container(
                          height: 1,
                          width: double.infinity,
                          color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                        ),
                      ),
                      Padding(
                          padding: const EdgeInsets.only(bottom: 27),
                          child: smallHeading('LOCATION')),
                      //location text
                      InkWell(
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (context) => MapViewScreen(
                                    myLocation: LatLng(
                                        double.parse(widget.booking!.lat!),
                                        double.parse(widget.booking!.lng!)),
                                  )));
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 20,
                              color: ColorConsts.kCancelButtonColor,
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.8,
                              child: Text(
                                widget.booking!.bookingLocation ??
                                    'No location provided by the client',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 4,
                                style: const TextStyle(
                                  fontFamily: kFontFamily,
                                  fontSize: 16,
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 27, bottom: 27),
                        child: Container(
                          height: 1,
                          width: double.infinity,
                          color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                        ),
                      ),
                      Padding(
                          padding: const EdgeInsets.only(bottom: 27),
                          child: smallHeading('DESCRIPTION')),
                      //description text
                      Text(
                        widget.booking!.about,
                        style: const TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 16,
                          color: ColorConsts.kHeadingsAndLogosColor,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 27, bottom: 27),
                        child: Container(
                          height: 1,
                          width: double.infinity,
                          color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.only(bottom: 27),
                        child: smallHeading('PAYMENT METHOD'),
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          // a little icon and text card for payment method
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Row(
                              children: [
                                Icon(Icons.payments_outlined,
                                    color: ColorConsts.kAcceptButtonColor
                                        .withOpacity(0.5)),
                                const SizedBox(width: 10),
                                const Text('Cash ',
                                    style: TextStyle(
                                      fontFamily: kFontFamily,
                                      fontSize: 16,
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                      fontWeight: FontWeight.w400,
                                    )),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 27, bottom: 27),
                        child: Container(
                          height: 1,
                          width: double.infinity,
                          color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                        ),
                      ),

                      statusCard(widget.booking!.bookingStatus!.name,
                          '${statusGuidesPhotographer.firstWhere((element) => element['status'] == widget.booking!.bookingStatus!.name)['description']}'),
                      if ((widget.booking!.bookingStatus!.name != 'Withdrawn' &&
                          widget.booking!.bookingStatus!.name != 'Cancelled'))
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                                padding:
                                    const EdgeInsets.only(top: 27, bottom: 27),
                                child: smallHeading('ACTIONS')),
                            actions(widget.booking!.bookingStatus!.name),
                          ],
                        ),

                      if (widget.booking!.bookingStatus!.name == 'Completed')
                        reviewSection('Completed'),
                      const SizedBox(height: 10),
                      //if booking is withdrawn or cancelled dont show the deliverables
                      const SizedBox(
                        height: 40,
                      ),
                    ],
                  ),
                )
              : const SizedBox()),
    );
  }

  Widget actions(String? bookingStatus) {
    if (bookingStatus == 'Pending') {
      return SizedBox(
        width: MediaQuery.of(context).size.width,
        child: Row(
          children: [
            Expanded(
              child: actionButton(
                  title: 'Accept',
                  icon: const Icon(Icons.check_circle_outline,
                      color: ColorConsts.kAcceptButtonColor),
                  color: ColorConsts.kAcceptButtonColor,
                  onPressed: () async {
                    EasyLoading.show(status: 'Confirming your booking...');
                    int status =
                        await Provider.of<BookingP>(context, listen: false)
                            .updateStatus(widget.booking!.id!, 'Confirmed');

                    if (status == 200) {
                      EasyLoading.showSuccess('Booking confirmed');
                      setState(() {
                        widget.booking!.bookingStatus!.name = 'Confirmed';
                        bookingStatus = 'Confirmed';
                      });
                      Provider.of<PhotoVaultP>(context, listen: false)
                          .getDeliverables(widget.booking!.id!);

                      //add the event to the calendar
                    } else if (status == 406) {
                      EasyLoading.dismiss();

                      setState(() {
                        isError = true;
                        error =
                            'You have already confirmed a booking at this time and slot';
                      });
                    } else {
                      EasyLoading.showError('Failed to update status');
                    }
                  }),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: actionButton(
                  title: 'Cancel',
                  icon: const Icon(Icons.cancel_outlined,
                      color: ColorConsts.kCancelButtonColor),
                  color: ColorConsts.kCancelButtonColor,
                  onPressed: () async {
                    EasyLoading.show(status: 'Cancelling your booking...');

                    int status =
                        await Provider.of<BookingP>(context, listen: false)
                            .updateStatus(widget.booking!.id!, 'Cancelled');
                    if (status == 200) {
                      EasyLoading.dismiss();

                      setState(() {
                        widget.booking!.bookingStatus!.name = 'Cancelled';

                        bookingStatus = 'Cancelled';
                      });
                      Provider.of<PhotoVaultP>(context, listen: false)
                          .getDeliverables(widget.booking!.id!);

                      //add the event to the calendar
                    } else if (status == 406) {
                      EasyLoading.dismiss();

                      setState(() {
                        isError = true;
                        error =
                            'You have already confirmed a booking at this time and slot';
                      });
                    } else {
                      EasyLoading.showError('Failed to update status');
                    }
                  }),
            )
          ],
        ),
      );
    }
    if (bookingStatus == 'Confirmed') {
      return Column(
        children: [
          uploadPhotosButton(bookingStatus),
          const SizedBox(
            height: 10,
          ),
          deliverPhotos()
        ],
      );
    }
    if (bookingStatus == 'Delivered') {
      return Column(
        children: [
          uploadPhotosButton(bookingStatus),
        ],
      );
    }
    if (bookingStatus == 'Completed') {
      return SizedBox(
          width: MediaQuery.of(context).size.width, child: viewPhotos());
    } else {
      return const SizedBox();
    }
  }

  Widget uploadPhotosButton(bookingStatus) => Consumer<PhotoVaultP>(builder: (
        context,
        PhotoVaultP photovault,
        child,
      ) {
        if (photovault.isloading) {
          return uploadButtonShimmer(context);
        }
        if (photovault.deliverables.isEmpty) {
          return const Text(
            'No deliverables found',
            style: TextStyle(
              fontFamily: kFontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          );
        }
        if (photovault.deliverables
            .where((element) => element.booking.id == widget.booking!.id)
            .isEmpty) {
          return SizedBox(
            width: MediaQuery.of(context).size.width,
            //show an error message
            child: const Text(
              'There is a error with this booking please contact support',
              style: TextStyle(
                fontFamily: kFontFamily,
                fontSize: 16,
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        } else {
          return SizedBox(
            width: MediaQuery.of(context).size.width,
            child: actionButton(
                fill: false,
                title: bookingStatus != 'Confirmed'
                    ? 'Edit Photos'
                    : 'Upload Photos',
                icon: SvgPicture.asset(
                  'assets/icons/upload.svg',
                  height: 20,
                  fit: BoxFit.fitWidth,
                  allowDrawingOutsideViewBox: true,
                ),
                color: ColorConsts.kHighlightColor,
                onPressed: () async {
                  await GoRouter.of(context)
                      .push('/${UploadManagerScreen.routeName}', extra: {
                    "showUploadButton":
                        bookingStatus == 'Delivered' ? false : true,
                    "folderName": photovault.folderName ?? '',
                    "bookingId": int.parse(photovault.folderName!.split('/')[1])
                  });
                }),
          );
        }
      });

  Widget deliverPhotos() {
    var jobs = Provider.of<FileUploadProvider>(context, listen: false).jobs;
    bool isUploading = false;
    if (jobs.isNotEmpty) {
      Job? job =
          jobs.firstWhereOrNull((a) => a.bookingId == widget.booking!.id!);
      isUploading = job != null ? job.uploading : false;
    }
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: actionButton(
          title: 'Deliver Photos',
          icon: SvgPicture.asset(
            'assets/icons/deliver.svg',
            height: 20,
            fit: BoxFit.fitWidth,
            allowDrawingOutsideViewBox: true,
          ),
          color: Colors.green.withOpacity(0.8),
          onPressed: isUploading == true
              ? () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'Cannot deliver the photoshoot while photos are uploading. Please try again after the upload is complete.',
                      ),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      margin: EdgeInsets.only(
                        bottom: MediaQuery.of(context).size.height - 100,
                        right: 20,
                        left: 20,
                      ),
                    ),
                  );
                }
              : () {
                  EasyLoading.show(status: 'Please wait...');
                  Provider.of<PhotoVaultP>(context, listen: false)
                      .getDownloadLink(widget.booking!.id!)
                      .then((value) => {
                            Provider.of<BookingP>(context, listen: false)
                                .updateStatus(widget.booking!.id!, 'Delivered')
                                .then((value) => {
                                      if (value == 400)
                                        {
                                          EasyLoading.dismiss(),
                                          setState(() {
                                            isError = true;
                                            error =
                                                'Please upload images before marking the job as done';
                                          })
                                        }
                                      else
                                        {
                                          Provider.of<PhotoVaultP>(context,
                                                  listen: false)
                                              .getDeliverables(
                                                  widget.booking!.id!),
                                          setState(() {
                                            widget.booking!.bookingStatus
                                                ?.name = 'Delivered';
                                          }),
                                          EasyLoading.dismiss(),
                                        }
                                    })
                          });
                }),
    );
  }

  Widget viewPhotos() => Consumer<PhotoVaultP>(
        builder: (context, PhotoVaultP photovault, child) {
          if (photovault.isloading) {
            return uploadButtonShimmer(context);
          }
          if (photovault.deliverables.isEmpty) {
            return const Text(
              'No deliverables found',
              style: TextStyle(
                fontFamily: kFontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            );
          } else {
            return SizedBox(
              width: MediaQuery.of(context).size.width,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        GoRouter.of(context).push(
                          '/${ViewPhotosScreen.routeName}',
                        );
                      },
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: ColorConsts.kHighlightColor,
                          ),
                        ),
                        child: const Center(
                          child: Text('View Photos',
                              style: TextStyle(
                                fontFamily: kFontFamily,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              )),
                        ),
                      ),
                    ),
                  ),
                  if (photovault.deliverables
                          .where((element) =>
                              element.booking.id == widget.booking!.id)
                          .first
                          .downloadable ==
                      true)
                    if (photovault.deliverables
                            .where((element) =>
                                element.booking.id == widget.booking!.id)
                            .first
                            .totalFiles! >
                        0)
                      IconButton(
                        icon: const Icon(Icons.download,
                            color: ColorConsts.kHeadingsAndLogosColor,
                            size: 30),
                        onPressed: () async {
                          var dio = Dio();
                          var downloadLink = photovault.deliverables
                              .where((element) =>
                                  element.booking.id == widget.booking!.id)
                              .first
                              .downloadLink;
                          launchUrl(Uri.parse(downloadLink!));
                          //filename as booking id and current date wit extension of .zip
                          var fileName =
                              '${widget.booking!.id.toString()}_${DateTime.now().toString()}.zip';
                          //get external storage directory
                          var dir = await getTemporaryDirectory();
                          debugPrint(dir.path);
                          //create path to save file
                          var filePath = '${dir.path}/$fileName';
                          final notificationPush =
                              FlutterLocalNotificationsPlugin();
                          //ask for storage permission if not granted already
                          if (await Permission.storage.request().isGranted) {
                            //download file
                            debugPrint(downloadLink);
                            await dio.download(downloadLink, filePath,
                                onReceiveProgress: (rec, total) {
                              //show local notification
                              final int progress =
                                  ((rec / total) * 100).toInt();

                              notificationPush.show(
                                0,
                                'Downloading file',
                                'Downloaded $progress% (${rec ~/ 1024}KB / ${total ~/ 1024}KB)',
                                NotificationDetails(
                                  android: AndroidNotificationDetails(
                                    'channel id',
                                    'channel NAME',
                                    priority: Priority.high,
                                    importance: Importance.min,
                                    ongoing: true,
                                    //show progress bar
                                    showProgress: true,
                                    progress: progress,
                                    maxProgress: 100,
                                  ),
                                ),
                              );
                              if (progress == 100) {
                                //dismiss notification when download is complete
                                notificationPush.cancel(0);
                                //send notification to user for download complete
                                notificationPush.show(
                                  0,
                                  'Download complete',
                                  'Downloaded $progress% (${rec ~/ 1024}KB / ${total ~/ 1024}KB)',
                                  NotificationDetails(
                                    android: AndroidNotificationDetails(
                                      'channel id',
                                      'channel NAME',
                                      priority: Priority.high,
                                      importance: Importance.max,
                                      ongoing: false,
                                      //show progress bar
                                      showProgress: false,
                                      progress: progress,
                                      maxProgress: 100,
                                    ),
                                  ),
                                );
                              }
                            });
                            //move file to downloads folder
                          } else {
                            //if permission is not granted
                            print('Permission not granted');
                          }
                        },
                      ),
                ],
              ),
            );
          }
        },
      );

  Consumer<ReviewsProvider> reviewSection(String currentStatus) {
    return Consumer<ReviewsProvider>(
      builder: (context, ReviewsProvider reviewsp, child) {
        return FutureBuilder(
          future: reviewsp.fetchReviewsByBookingId(widget.booking!.id!),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Container();
            }
            if (snapshot.hasData) {
              if (snapshot.data!.isNotEmpty) {
                if (snapshot.data![0].reviewReply == null) {
                  return addRatingForm(snapshot.data![0].id);
                } else {
                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(
                          height: 20,
                        ),
                        smallHeading('CLIENT REVIEW'),
                        reviewCard(snapshot.data![0]),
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
                                smallHeading('YOUR REPLY'),
                                reviewCard(reply),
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
      },
    );
  }

  Widget addRatingForm(int? id) {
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
          smallHeading(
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
              index < ratingSelected
                  ? Icons.star_rounded // Use filled star for rated items
                  : Icons.star_border_rounded,
              color: const Color(0xffFF9500),
            ),
            onRatingUpdate: (rating) {
              setState(() {
                ratingSelected = int.parse(rating.toString().split('.').first);
              });
            },
          ),
          const SizedBox(height: 20),
          Form(
            key: formKey,
            child: TextFormField(
              textCapitalization: TextCapitalization.sentences,
              controller: reviewController,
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
            title: 'Submit',
            onPressed: () {
              //validate the form
              formKey.currentState!.validate();
              //submit the review
              if (ratingSelected == 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Please select a rating',
                      style: TextStyle(
                        fontFamily: kFontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
                return;
              }

              Provider.of<ReviewsProvider>(context, listen: false)
                  .replyReview(
                id!,
                reviewController.text,
                ratingSelected,
              )
                  .then((value) {
                if (value == 200) {
                  //show a snackbar
                  setState(() {
                    error = 'Review added Successfully';
                    isError = false;
                  });
                  Provider.of<ReviewsProvider>(context, listen: false)
                      .refreshReviews();
                  //clear the form
                  reviewController.clear();
                } else {
                  //show a snackbar
                  setState(() {
                    error = 'Failed to add review';
                    isError = true;
                  });
                }
              });
            },
          ),
//
        ],
      ),
    );
  }
}
