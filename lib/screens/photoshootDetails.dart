import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import "package:flutter/material.dart";
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:lecle_downloads_path_provider/lecle_downloads_path_provider.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/photovault/files.dart';
import 'package:nyoko/widgets/photoshoots/halfbutton.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

//ReceivePort _port = ReceivePort();

class PhotoshootDetailsScreen extends StatefulWidget {
  static const routeName = '/photoshoot-details';
  final int bookingId;
  BookingModel? booking;
  PhotoshootDetailsScreen({super.key, required this.bookingId, this.booking});

  @override
  State<PhotoshootDetailsScreen> createState() =>
      _PhotoshootDetailsScreenState();
}

class _PhotoshootDetailsScreenState extends State<PhotoshootDetailsScreen> {
  TextEditingController _reviewController = TextEditingController();
  //form key for review form
  final _formKey = GlobalKey<FormState>();
  @override
  // void initState() {
  //   super.initState();
  //   IsolateNameServer.registerPortWithName(
  //       _port.sendPort, 'downloader_send_port');
  //   _port.listen((dynamic data) {
  //     String id = data[0];
  //     DownloadTaskStatus status = data[1];
  //     int progress = data[2];
  //     print('id: $id, status: $status, progress: $progress');
  //   });
  //   FlutterDownloader.registerCallback(downloadCallback);
  // }

  // @pragma('vm:entry-point')
  // static void downloadCallback(
  //     String id, DownloadTaskStatus status, int progress) {
  //   final SendPort send =
  //       IsolateNameServer.lookupPortByName('downloader_send_port')!;
  //   send.send([id, status, progress]);
  // }
  //dispose the controller
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<PhotoVaultP>(context, listen: false).getDeliverables();
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    return Scaffold(
      appBar: AppBar(title: TopBar(title: "NYOKO", logedIn: true)),
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Photoshoot Details',
                  style: TextStyle(
                    fontFamily: kFontFamily,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  )),
              TextButton(
                  onPressed: () {},
                  child: const Text('(View Receipt)',
                      style: TextStyle(color: kTextColor))),
              const Text(
                  '(Will be available once your photoshoot is completed)',
                  style: TextStyle(
                    fontFamily: kFontFamily,
                    fontSize: 16,
                    color: kInputFieldColor,
                    fontWeight: FontWeight.w400,
                  )),
              const Text('Payment Method',
                  style: TextStyle(
                    fontFamily: kFontFamily,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  )),
              const SizedBox(height: 10),
              const Text('Cash Payment',
                  style: TextStyle(
                    fontFamily: kFontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  )),
              const SizedBox(height: 10),
              const Text('Dicription',
                  style: TextStyle(
                    fontFamily: kFontFamily,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  )),
              const SizedBox(height: 10),
              Text('${widget.booking?.about}',
                  style: const TextStyle(
                    fontFamily: kFontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  )),
              const SizedBox(height: 10),
              const Text('Photoshoot Activity',
                  style: TextStyle(
                    fontFamily: kFontFamily,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  )),
              const SizedBox(height: 10),
              if (!isPhotographer &&
                  widget.booking!.bookingStatus?.name == 'Pending')
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: Column(
                    children: [
                      const Text(
                          'Your photoshoot request is pending. You will be notified once the photographer accepts your request.',
                          style: TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          )),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          buttonCustomModified(
                            title: 'Withdraw Request',
                            onPressed: () {
                              Provider.of<BookingP>(context, listen: false)
                                  .updateStatus(widget.bookingId, 'Withdrawn');
                              setState(() {
                                widget.booking!.bookingStatus?.name =
                                    'Withdrawn';
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              if (!isPhotographer &&
                      widget.booking!.bookingStatus?.name == 'Delivered' ||
                  widget.booking!.bookingStatus?.name == 'Completed')
                Consumer<PhotoVaultP>(
                  builder: (context, PhotoVaultP photovault, child) {
                    if (photovault.deliverables.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            var deliverables = photovault.deliverables;
                            for (var element in deliverables) {
                              if (element.booking.id == widget.bookingId) {
                                //if it have folder
                                //check type of folder
                                if (element.folder.toString() != '') {
                                  PersistentNavBarNavigator.pushNewScreen(
                                    context,
                                    screen: FilesScreen(
                                      folderName: element.folder ?? '',
                                    ),
                                    withNavBar: true,
                                  );
                                } else {
                                  Provider.of<PhotoVaultP>(context,
                                          listen: false)
                                      .makeDeliverable(widget.bookingId)
                                      .then((value) => {
                                            element.folder =
                                                '/${widget.bookingId.toString()}',
                                            PersistentNavBarNavigator
                                                .pushNewScreen(
                                              context,
                                              screen: FilesScreen(
                                                folderName:
                                                    element.folder ?? '',
                                              ),
                                              withNavBar: true,
                                            ),
                                          });
                                }
                              }
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: kAccentColor,
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.upload_file,
                                    color: kSecondaryColor, size: 30),
                                SizedBox(height: 10),
                                Text(
                                    !isPhotographer
                                        ? 'View Photos'
                                        : 'Upload Photos',
                                    style: TextStyle(
                                      fontFamily: kFontFamily,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    )),
                              ],
                            ),
                          ),
                        ),
                        if (photovault.deliverables
                                .where((element) =>
                                    element.booking.id == widget.bookingId)
                                .first
                                .downloadable ==
                            true)
                          IconButton(
                            icon: const Icon(Icons.download,
                                color: kSecondaryColor, size: 30),
                            onPressed: () async {
                              var dio = Dio();
                              var downloadLink = photovault.deliverables
                                  .where((element) =>
                                      element.booking.id == widget.bookingId)
                                  .first
                                  .downloadLink;
                              //filename as booking id and current date wit extension of .zip
                              var fileName =
                                  '${widget.bookingId.toString()}_${DateTime.now().toString()}.zip';
                              //get external storage directory
                              var dir = await getTemporaryDirectory();
                              //create path to save file
                              var filePath = '${dir.path}/$fileName';
                              final notificationPush =
                                  FlutterLocalNotificationsPlugin();
                              //ask for storage permission if not granted already
                              if (await Permission.storage
                                  .request()
                                  .isGranted) {
                                //download file
                                await dio.download(downloadLink!, filePath,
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
                                        importance: Importance.max,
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
                    );
                  },
                ),

              if (isPhotographer &&
                  widget.booking!.bookingStatus?.name == 'Pending')
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: Column(
                    children: [
                      Text(
                          'You have a new photoshoot request from ${widget.booking?.user?.firstName} ${widget.booking?.user?.lastName} ',
                          style: const TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          )),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          buttonCustomModified(
                            title: 'Accept Photoshoot',
                            onPressed: () {
                              Provider.of<PhotoVaultP>(context, listen: false)
                                  .makeDeliverable(widget.bookingId)
                                  .then((value) => {
                                        Provider.of<BookingP>(context,
                                                listen: false)
                                            .updateStatus(
                                                widget.bookingId, 'Confirmed'),
                                      });
                              Provider.of<BookingP>(context, listen: false)
                                  .updateStatus(widget.bookingId, 'Confirmed');
                            },
                          ),
                          const SizedBox(width: 10),
                          buttonCustomModified(
                            title: 'Reject',
                            color: Colors.red,
                            onPressed: () {
                              Provider.of<BookingP>(context, listen: false)
                                  .updateStatus(widget.bookingId, 'Rejected');
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              if (isPhotographer &&
                      widget.booking!.bookingStatus?.name == 'Confirmed' ||
                  isPhotographer &&
                      widget.booking!.bookingStatus?.name == 'Rejected' ||
                  isPhotographer &&
                      widget.booking!.bookingStatus?.name == 'Delivered' ||
                  isPhotographer &&
                      widget.booking!.bookingStatus?.name == 'Completed')
                Consumer<PhotoVaultP>(
                  builder: (context, PhotoVaultP photovault, child) {
                    if (photovault.deliverables.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            var deliverables = photovault.deliverables;
                            for (var element in deliverables) {
                              if (element.booking.id == widget.bookingId) {
                                //if it have folder
                                //check type of folder
                                if (element.folder.toString() != '') {
                                  PersistentNavBarNavigator.pushNewScreen(
                                    context,
                                    screen: FilesScreen(
                                      folderName: element.folder ?? '',
                                    ),
                                    withNavBar: true,
                                  );
                                } else {
                                  Provider.of<PhotoVaultP>(context,
                                          listen: false)
                                      .makeDeliverable(widget.bookingId)
                                      .then((value) => {
                                            element.folder =
                                                '/${widget.bookingId.toString()}',
                                            PersistentNavBarNavigator
                                                .pushNewScreen(
                                              context,
                                              screen: FilesScreen(
                                                folderName:
                                                    element.folder ?? '',
                                              ),
                                              withNavBar: true,
                                            ),
                                          });
                                }
                              }
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: kAccentColor,
                            ),
                            child: const Column(
                              children: [
                                Icon(Icons.upload_file,
                                    color: kSecondaryColor, size: 30),
                                SizedBox(height: 10),
                                Text('Upload Photos',
                                    style: TextStyle(
                                      fontFamily: kFontFamily,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    )),
                              ],
                            ),
                          ),
                        ),
                        if (photovault.deliverables
                                .where((element) =>
                                    element.booking.id == widget.bookingId)
                                .first
                                .downloadable ==
                            true)
                          IconButton(
                            icon: const Icon(Icons.download,
                                color: kSecondaryColor, size: 30),
                            onPressed: () async {
                              var dio = Dio();
                              var downloadLink = photovault.deliverables
                                  .where((element) =>
                                      element.booking.id == widget.bookingId)
                                  .first
                                  .downloadLink;
                              //filename as booking id and current date wit extension of .zip
                              var fileName =
                                  '${widget.bookingId.toString()}_${DateTime.now().toString()}.zip';
                              //get external storage directory
                              var dir =
                                  await DownloadsPath.downloadsDirectory();
                              debugPrint(dir?.path);
                              //create path to save file
                              var filePath = '${dir?.path}/$fileName';
                              final notificationPush =
                                  FlutterLocalNotificationsPlugin();
                              //ask for storage permission if not granted already
                              if (await Permission.storage
                                  .request()
                                  .isGranted) {
                                //download file
                                await dio.download(downloadLink!, filePath,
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
                                        importance: Importance.max,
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
                    );
                  },
                ),
              if (isPhotographer &&
                      widget.booking!.bookingStatus?.name == 'Confirmed' ||
                  isPhotographer &&
                      widget.booking!.bookingStatus?.name == 'Rejected' ||
                  isPhotographer &&
                      widget.booking!.bookingStatus?.name == 'Delivered')
                const SizedBox(
                  height: 15,
                ),
              if (isPhotographer &&
                      widget.booking!.bookingStatus?.name == 'Confirmed' ||
                  isPhotographer &&
                      widget.booking!.bookingStatus?.name == 'Rejected')
                buttonCustom(
                  title: 'Deliver Photoshoot',
                  onPressed: () {
                    Provider.of<PhotoVaultP>(context, listen: false)
                        .getDownloadLink(widget.bookingId)
                        .then((value) => {
                              Provider.of<BookingP>(context, listen: false)
                                  .updateStatus(widget.bookingId, 'Delivered'),
                              setState(() {
                                widget.booking!.bookingStatus?.name =
                                    'Delivered';
                              }),
                            });
                  },
                ),
              if (isPhotographer &&
                  widget.booking!.bookingStatus?.name == 'Delivered')
                buttonCustom(
                  title: 'Delivered',
                  onPressed: () {},
                ),
              if (!isPhotographer &&
                  widget.booking!.bookingStatus?.name == 'Confirmed')
                const SizedBox(
                  height: 15,
                ),
              if (!isPhotographer &&
                  widget.booking!.bookingStatus?.name == 'Confirmed')
                const Text(
                    'Waiting for photographer to deliver photoshoot you can see the status in the booking details',
                    style: TextStyle(
                      fontFamily: kFontFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    )),
              if (!isPhotographer &&
                  widget.booking!.bookingStatus?.name == 'Delivered')
                buttonCustom(
                  title: 'Complete Photoshoot',
                  onPressed: () {
                    Provider.of<BookingP>(context, listen: false)
                        .updateStatus(widget.bookingId, 'Completed');
                    setState(() {
                      widget.booking!.bookingStatus?.name = 'Completed';
                    });
                  },
                ),

              const SizedBox(height: 10),
              //show a box with the current status of the booking and what to do next
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: kPrimaryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Booking Status',
                      style: TextStyle(
                        fontFamily: kFontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Status:',
                          style: TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${widget.booking?.bookingStatus?.name}',
                          style: const TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    //show a little description of the status
                    if (widget.booking!.bookingStatus?.name == 'Pending')
                      const Text(
                        'Your booking is pending please wait for the photographer to confirm your booking',
                        style: TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (widget.booking!.bookingStatus?.name == 'Confirmed')
                      const Text(
                        'Your booking is confirmed please wait for the photographer to deliver your photoshoot',
                        style: TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (widget.booking!.bookingStatus?.name == 'Rejected')
                      const Text(
                        'Your booking is rejected please try again with another photographer',
                        style: TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                    if (widget.booking!.bookingStatus?.name == 'Delivered')
                      const Text(
                        'Your booking is Delivered please confirm the photoshoot',
                        style: TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (widget.booking!.bookingStatus?.name == 'Completed')
                      const Text(
                        'Your booking is completed you can download the photoshoot from the download button',
                        style: TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              //show a disablerd button if the booking is completed
              if (widget.booking!.bookingStatus?.name == 'Completed')
                buttonCustom(
                  title: 'Completed',
                  onPressed: () {},
                ),

              const SizedBox(height: 10),
              if (widget.booking!.bookingStatus?.name == 'Completed')
                Consumer<ReviewsProvider>(
                  builder: (context, ReviewsProvider reviewsp, child) {
                    return FutureBuilder(
                      future:
                          reviewsp.fetchReviewsByBookingId(widget.bookingId),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          if (snapshot.data!.isEmpty) {
                            int? rating;

                            return Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: kPrimaryColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  //ask user to review the photoshoot
                                  const Text(
                                    'Review the photoshoot',
                                    style: TextStyle(
                                      fontFamily: kFontFamily,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  RatingBar.builder(
                                    initialRating: 0,
                                    minRating: 1,
                                    direction: Axis.horizontal,
                                    allowHalfRating: true,
                                    itemCount: 5,
                                    itemSize: 30,
                                    unratedColor: kAccentColor,
                                    itemPadding: const EdgeInsets.symmetric(
                                        horizontal: 4.0),
                                    itemBuilder: (context, _) => const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                    ),
                                    onRatingUpdate: (rating) {
                                      setState(() {
                                        rating = rating;
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 10),
                                  Form(
                                    key: _formKey,
                                    child: TextFormField(
                                      controller: _reviewController,
                                      cursorColor: kSecondaryColor,
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return 'Please enter your review';
                                        }
                                      },
                                      decoration: InputDecoration(
                                        hintText: 'Write your review here',
                                        hintStyle: const TextStyle(
                                          fontFamily: kFontFamily,
                                          fontSize: 16,
                                          color: kSecondaryColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: kSecondaryColor,
                                          ),
                                        ),
                                      ),
                                      maxLines: 5,
                                      minLines: 3,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  buttonCustom(
                                    title: 'Submit',
                                    onPressed: () {
                                      //validate the form
                                      _formKey.currentState!.validate();
                                      //submit the review
                                      CreateReview review = CreateReview(
                                        bookingId: widget.booking?.id ?? 0,
                                        userId: 0,
                                        photographerId:
                                            widget.booking!.photographer!.id ??
                                                0,
                                        rating: rating ?? 0,
                                        review: _reviewController.text,
                                      );
                                      debugPrint(
                                          widget.booking?.id.toString() ?? '0');

                                      reviewsp
                                          .sendReview(
                                        review,
                                      )
                                          .then((value) {
                                        if (value == 201) {
                                          //show a snackbar
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Review added successfully',
                                                style: TextStyle(
                                                  fontFamily: kFontFamily,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          );
                                          //clear the form
                                          _reviewController.clear();
                                        } else {
                                          //show a snackbar
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Failed to add review',
                                                style: TextStyle(
                                                  fontFamily: kFontFamily,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          );
                                        }
                                      });
                                    },
                                  ),

                                  //
                                ],
                              ),
                            );
                          } else {
                            //show the reviews
                            return Container(
                              decoration: BoxDecoration(
                                color: kPrimaryColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Reviews',
                                    style: TextStyle(
                                      fontFamily: kFontFamily,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: snapshot.data!.length,
                                    itemBuilder: (context, index) {
                                      return Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'test',
                                                style: const TextStyle(
                                                  fontFamily: kFontFamily,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              RatingBar.builder(
                                                initialRating: snapshot
                                                        .data![index].rating
                                                        ?.toDouble() ??
                                                    0,
                                                minRating: 1,
                                                direction: Axis.horizontal,
                                                allowHalfRating: true,
                                                itemCount: 5,
                                                itemSize: 20,
                                                itemPadding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 4.0),
                                                itemBuilder: (context, _) =>
                                                    const Icon(
                                                  Icons.star,
                                                  color: Colors.amber,
                                                ),
                                                onRatingUpdate: (rating) {
                                                  print(rating);
                                                },
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            '${snapshot.data![index].review}',
                                            style: const TextStyle(
                                              fontFamily: kFontFamily,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              ),
                            );
                          }
                        } else {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                      },
                    );
                  },
                ),
              const SizedBox(height: 10),
              //booking details card
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: kPrimaryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //row from photographer screen with round avatar and name of photographer on other side
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const SizedBox(width: 20),
                        CircleAvatar(
                          radius: 50,
                          backgroundImage: CachedNetworkImageProvider(
                            '${widget.booking?.user?.profilePhoto}',
                          ),
                        ),
                        const SizedBox(width: 20),
                        Flexible(
                          fit: FlexFit.loose,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${widget.booking?.user?.firstName} ${widget.booking?.user?.lastName}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    color: kSecondaryColor,
                                  ),
                                  Flexible(
                                    fit: FlexFit.loose,
                                    child: Text(
                                      '${widget.booking?.location?[0].address}',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontFamily: kFontFamily,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Row(
                                children: [
                                  Icon(
                                    Icons.star,
                                    color: kSecondaryColor,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    '4.5 (100 reviews)',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: kAccentColor,
                          width: 2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Start Date: ',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: kFontFamily,
                                    color: kSecondaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Text(
                                  '${widget.booking?.startDate.day}/${widget.booking?.startDate.month}/${widget.booking?.startDate.year} ${widget.booking?.startDate.hour}:${widget.booking?.startDate.minute}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontFamily: kFontFamily,
                                    color: kSecondaryColor,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            //devide line
                            Container(
                              height: 1,
                              color: kAccentColor,
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'End Date: ',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: kFontFamily,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Text(
                                  '${widget.booking?.endDate.day}/${widget.booking?.endDate.month}/${widget.booking?.endDate.year} ${widget.booking?.endDate.hour}:${widget.booking?.endDate.minute}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontFamily: kFontFamily,
                                    color: kSecondaryColor,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            //devide line
                            Container(
                              height: 1,
                              color: kAccentColor,
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'package: ',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontFamily: kFontFamily,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Flexible(
                                  fit: FlexFit.loose,
                                  child: Text(
                                    '${widget.booking?.bookingItemId.name}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontFamily: kFontFamily,
                                      color: kSecondaryColor,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            //devide line
                            Container(
                              height: 1,
                              color: kAccentColor,
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Price: ',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontFamily: kFontFamily,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Text(
                                  '${widget.booking?.bookingItemId.price}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontFamily: kFontFamily,
                                    color: kSecondaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
