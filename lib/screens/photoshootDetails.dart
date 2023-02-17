// ignore: file_names
import 'dart:isolate';
import 'dart:ui';

import "package:flutter/material.dart";
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

//ReceivePort _port = ReceivePort();

class PhotoshootDetailsScreen extends StatefulWidget {
  static const routeName = '/photoshoot-details';
  final int bookingId;
  const PhotoshootDetailsScreen({super.key, required this.bookingId});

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
                const Text('Confirm Photoshoot is conducted',
                    style: TextStyle(
                      fontFamily: kFontFamily,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    )),
                const SizedBox(height: 10),
                const Text(
                    '''Please confirm to mark your photoshoot done. After this, you can download the photos shared by your photographer.''',
                    style: TextStyle(
                      fontFamily: kFontFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    )),
                const SizedBox(height: 10),
                Consumer<PhotoVaultP>(
                  builder: (context, PhotoVaultP photovault, child) {
                    return Row(
                      children: [
                        submitBtnCommon(
                          text: 'Attach Diliverables',
                          onPressed: () {
                            var deliverables = photovault.deliverables;
                            for (var element in deliverables) {
                              if (element.booking.id == widget.bookingId) {
                                //if it have folder
                                //check type of folder
                                print(element.folder.toString());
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
                        ),
                        //if download url is not null then show download button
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
                              // print(photovault.deliverables
                              //     .where((element) =>
                              //         element.booking.id == widget.bookingId)
                              //     .first
                              //     .downloadLink!);

                              // await FlutterDownloader.enqueue(
                              //   url: photovault.deliverables
                              //       .where((element) =>
                              //           element.booking.id == widget.bookingId)
                              //       .first
                              //       .downloadLink!,
                              //   savedDir: '/storage/emulated/0/Download',
                              //   showNotification: true,
                              //   openFileFromNotification: true,
                              // );
                            },
                          ),
                      ],
                    );
                  },
                ),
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
                    })
              ],
            ),
          ),
        ),
        bottomNavigationBar: const BottomBar(
          currentIndex: 2,
        ));
  }
}
