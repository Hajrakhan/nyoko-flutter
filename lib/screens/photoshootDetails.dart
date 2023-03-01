import 'package:dio/dio.dart';
import "package:flutter/material.dart";
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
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
                if (isPhotographer &&
                    widget.booking!.bookingStatus?.name == 'Pending')
                  buttonCustom(
                    title: 'Accept Photoshoot',
                    onPressed: () {
                      Provider.of<BookingP>(context, listen: false)
                          .updateStatus(widget.bookingId, 'Confirmed');
                    },
                  ),
                if (isPhotographer &&
                        widget.booking!.bookingStatus?.name == 'Confirmed' ||
                    isPhotographer &&
                        widget.booking!.bookingStatus?.name == 'Rejected' ||
                    isPhotographer &&
                        widget.booking!.bookingStatus?.name == 'Dilivered')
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
                                    Navigator.pushNamed(
                                        context, '/photovault/files',
                                        arguments: element.folder);
                                  } else {
                                    Provider.of<PhotoVaultP>(context,
                                            listen: false)
                                        .makeDeliverable(widget.bookingId)
                                        .then((value) => {
                                              element.folder =
                                                  '/${widget.bookingId.toString()}',
                                              Navigator.pushNamed(
                                                  context, '/photovault/files',
                                                  arguments: element.folder),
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
                                children: const [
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
                                  .downloadLink !=
                              null)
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
                                var filePath = '${dir!.path}/$fileName';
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
                        widget.booking!.bookingStatus?.name == 'Dilivered')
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
                      Provider.of<BookingP>(context, listen: false)
                          .updateStatus(widget.bookingId, 'Dilivered');
                      setState(() {
                        widget.booking!.bookingStatus?.name = 'Dilivered';
                      });
                    },
                  ),
                if (isPhotographer &&
                    widget.booking!.bookingStatus?.name == 'Dilivered')
                  buttonCustom(
                    title: 'Dilivered',
                    onPressed: () {},
                  ),
                const Text(
                    '''Please confirm to mark your photoshoot done. After this, you can download the photos shared by your photographer.''',
                    style: TextStyle(
                      fontFamily: kFontFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    )),
                const SizedBox(height: 10),
                SizedBox(height: 10),
                const Text('Mark Photoshoot as done',
                    style: TextStyle(
                      fontFamily: kFontFamily,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    )),
                const SizedBox(height: 10),
                isPhotographer
                    ? const Text(
                        '''Please confirm to mark your photoshoot done. After this, user can download the photos shared by you.''',
                        style: TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ))
                    : const Text(
                        '''Please confirm to mark your photoshoot done. After this, you can download the photos shared by your photographer.''',
                        style: TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        )),
                const SizedBox(height: 10),
                buttonCustom(
                    title: 'Diliver',
                    onPressed: () {
                      Provider.of<BookingP>(context, listen: false)
                          .updateStatus(widget.bookingId, "Dilivered")
                          .then((value) => {
                                if (value == 200)
                                  {
                                    Provider.of<PhotoVaultP>(context,
                                            listen: false)
                                        .getDownloadLink(widget.bookingId)
                                  }
                              });
                    }),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const AuthBottomBar(
          currentIndex: 2,
        ));
  }
}
