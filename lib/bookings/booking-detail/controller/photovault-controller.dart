import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:gal/gal.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/bookings/photovault/file-manager-controller.dart';
import 'package:nyoko/models/deliverable.dart';
import 'package:nyoko/models/dropboxFile.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart';
import 'dart:html' if (dart.library.io) 'package:nyoko/Utils/random.dart'
    as html;

// import

import 'package:http/http.dart' as http;

class PhotovaultController extends GetxController {
  List<String> files = [];
  List<DropboxFileModel> dropboxFile = [];
  DeliverableModel? folderName;
  Rx<String> link = "".obs;
  RxBool isLoading = false.obs;
  String downloadImage =
      "https://ucee38c67402d5c0a083fdeba4a7.dl.dropboxusercontent.com/cd/0/inline/CUvOhRo1IvD6-JXXsjsR0nMYEDdo7KSLAnqtnNPZAgOsJLaCTZsyXHaSRfz69T9BGLLovKRwThgDoNGam6xyK_KPKKWnmtuVLTzWB2SZ9jUB5kLmbkG7v2mfnSQj0J0CUmPHwN5vB1iGanePcXDfAH_F/file#";
  FileManagerController filerManagerController =
      Get.put(FileManagerController());

  setVariables(bookingId) {
    filerManagerController.allFiles.value = [];
    filerManagerController.pendingPhotos.value = 0;
    filerManagerController.uploaded.value = 0;
    Job? job = filerManagerController.jobs.isNotEmpty
        ? filerManagerController.jobs
            .firstWhereOrNull((a) => a.bookingId == bookingId)
        : null;

    if (job != null) {
      // Combine pending, uploaded, and snapshot files into a single list

      if (job.uploading == true && job.uloadingFile != null) {
        filerManagerController.allFiles.add({
          "isLoading": true,
          "isFile": true,
          "url": job.uloadingFile!.path,
        });
      }
      filerManagerController.allFiles.addAll(job.uploadedFiles.map((file) => {
            "isLoading": false,
            "isFile": true,
            "url": file.path,
          }));
      filerManagerController.allFiles.addAll(job.pendingFiles.map((file) => {
            "isFile": true,
            "isLoading": true,
            "url": file.path,
          }));

      filerManagerController.pendingPhotos.value =
          filerManagerController.jobs.isNotEmpty
              // ignore: unnecessary_null_comparison
              ? (job != null ? job.pendingFiles.length : 0)
              : 0;
    }
    for (var element in dropboxFile) {
      filerManagerController.allFiles.add({
        "id": element.id,
        "isFile": false,
        "url": element.file,
      });
    }
    filerManagerController.uploaded.value =
        (filerManagerController.allFiles.length -
                    filerManagerController.pendingPhotos.value) <
                0
            ? 0
            : filerManagerController.allFiles.length -
                filerManagerController.pendingPhotos.value;

    filerManagerController.allFiles.refresh();
  }

  Future getDeliverables(bookingId) async {
    isLoading.value = true;
    PhotovaultBackend photovaultBackend = PhotovaultBackend();

    folderName = await photovaultBackend.getFolder(bookingId);
    if (folderName!.externalLink != null) {
      link.value = folderName!.externalLink!;
    }
    await getFiles(bookingId);
    isLoading.value = false;
  }

  Future<void> getFiles(int bookingId) async {
    PhotovaultBackend photovaultBackend = PhotovaultBackend();
    dropboxFile = await photovaultBackend.getPictures(bookingId);
    if (filerManagerController.jobs.isNotEmpty) {
      Iterable<Job> job = filerManagerController.jobs.where(
        (element) => element.bookingId == bookingId,
      );
      if (job.isNotEmpty) {
        job.first.uploadedFiles = [];
      }
    }
    files = dropboxFile.map((e) => e.file ?? '').toList();
  }

  //get download link
  Future<String> getDownloadLink(int bookingId) async {
    PhotovaultBackend photovaultBackend = PhotovaultBackend();
    String link = await photovaultBackend.downloadFilesUrl(bookingId);
    return link;
  }

  Future<void> deleteFile(int deliverableId, int? fileId) async {
    await PhotovaultBackend.deleteFile(deliverableId, fileId)
        .then((value) => {if (value == 200) {}});
  }

  uploadImages(context, bookingId) async {
    bool? temp = kIsWeb ? true : await checkForPermissions(context);
    if (temp == true) {
      ImagePicker()
          .pickMultiImage(imageQuality: 100, requestFullMetadata: false)
          .then((value) async => {
                //check if there is a job with the booking id
                if (filerManagerController.jobs
                    .any((element) => element.bookingId == bookingId))
                  {
                    //add the files to the job
                    print("file uploaded "),
                    await filerManagerController.addFilesToJob(
                      bookingId,
                      value,
                    ),
                    setVariables(bookingId),
                  }
                else
                  {
                    filerManagerController.createJob(bookingId),
                    await filerManagerController.addFilesToJob(
                      bookingId,
                      value,
                    ),
                    setVariables(bookingId),
                  },
                print("moving to upload "),

                await filerManagerController.uploadFiles(bookingId),
              });

      setVariables(bookingId);
    }
    EasyLoading.dismiss();
  }

  notify({
    String? text1,
    String? text2,
    int? progress,
    bool? sound,
    required String filePath,
  }) {
    final notificationPush = FlutterLocalNotificationsPlugin();

    return notificationPush.show(
        0,
        text1,
        text2,
        NotificationDetails(
          iOS: DarwinNotificationDetails(
            presentSound: sound!,
          ),
          android: AndroidNotificationDetails(
            'channel id',
            'channel NAME',
            priority: Priority.low,
            playSound: false,
            importance: Importance.low,
            ongoing: true,
            //show progress bar
            showProgress: true,
            progress: progress!,
            maxProgress: files.length + 1,
          ),
        ),
        payload: filePath);
  }

  downloadImagesWeb(bookingid) async {
    // if (kIsWeb) {
    //   var dio = Dio();
    //   var downloadLink =
    //       folderName!.downloadLink; // Assuming folderName has the downloadLink
    //   var fileName = '${bookingid.toString()}_${DateTime.now().toString()}.zip';

    //   // Start download using an HTML anchor element for web
    //   html.AnchorElement anchorElement = html.AnchorElement(href: downloadLink);
    //   anchorElement.download = fileName;
    //   anchorElement.click();

    //   // If you want to show download progress, Dio can handle that
    //   DateTime time1 = DateTime.now();
    //   await dio.download(folderName!.downloadLink!, fileName,
    //       onReceiveProgress: (rec, total) {
    //     //show download progress in the UI or console (optional)
    //     final int progress = ((rec / total) * 100).toInt();

    //     DateTime time2 = DateTime.now();
    //     if (time2.difference(time1).inSeconds > 5) {
    //       time1 = time2;
    //       // Optionally, update a UI element to show progress
    //       print(
    //           'Downloaded $progress% (${rec ~/ 1024}KB / ${total ~/ 1024}KB)');
    //     }

    //     if (progress == 100) {
    //       print('Download complete');
    //     }
    //   });
    // }
  }

  downloadImagesIOS(bookingid) async {
    var dio = Dio();
    var downloadLink = folderName!.downloadLink;
    launchUrl(Uri.parse(downloadLink!));
    var fileName = '${bookingid.toString()}_${DateTime.now().toString()}.zip';
    var dir = await getApplicationDocumentsDirectory();
    var filePath = '${dir.path}/$fileName';
    if (await Permission.storage.request().isGranted) {
      notify(
          filePath: filePath,
          text1: 'Downloading started',
          progress: 1,
          text2: 'Downloading files',
          sound: true);
      DateTime time1 = DateTime.now();
      await dio.download(downloadLink, filePath,
          onReceiveProgress: (rec, total) {
        //show local notification
        final int progress = ((rec / total) * 100).toInt();

        DateTime time2 = DateTime.now();
        if (time2.difference(time1).inSeconds > 5) {
          time1 = time2;
          notify(
              text1: 'Downloading',
              text2:
                  'Downloaded $progress% (${rec ~/ 1024}KB / ${total ~/ 1024}KB)',
              sound: false,
              progress: progress,
              filePath: filePath);
        }
        if (progress == 100) {
          notify(
              filePath: filePath,
              text1: 'Download complete',
              progress: progress,
              text2: 'You can view your photos by clicking here',
              sound: true);
        }
      });

      //move file to downloads folder
    } else {
      //if permission is not granted
      print('Permission not granted');
    }
  }

  downloadImages(bookingid) async {
    var dio = Dio();
    var downloadLink = folderName!.downloadLink;
    launchUrl(Uri.parse(downloadLink!));
    //filename as booking id and current date wit extension of .zip
    var fileName = '${bookingid.toString()}_${DateTime.now().toString()}.zip';
    //get external storage directory
    var dir = await getTemporaryDirectory();
    print(dir.path);
    //create path to save file
    var filePath = '${dir.path}/$fileName';
    final notificationPush = FlutterLocalNotificationsPlugin();
    //ask for storage permission if not granted already
    if (await Permission.storage.request().isGranted) {
      //download file
      await dio.download(downloadLink, filePath,
          onReceiveProgress: (rec, total) {
        //show local notification
        final int progress = ((rec / total) * 100).toInt();

        notificationPush.show(
          0,
          'Downloading file',
          'Downloaded $progress% (${rec ~/ 1024}KB / ${total ~/ 1024}KB)',
          NotificationDetails(
            android: AndroidNotificationDetails(
              'channel id',
              'channel NAME',
              priority: Priority.low,
              playSound: false,
              importance: Importance.low,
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
  }

  downloadOneImageWeb(String imageUrl) async {
    // try {
    //   final http.Response r = await http.get(
    //     Uri.parse(imageUrl),
    //   );

    //   final data = r.bodyBytes;
    //   final base64data = base64Encode(data);

    //   // then we create and AnchorElement with the html package
    //   final a = html.AnchorElement(href: 'data:image/jpeg;base64,$base64data');

    //   a.download = 'download.jpg';

    //   // and we click the AnchorElement which downloads the image
    //   a.click();
    //   // finally we remove the AnchorElement
    //   a.remove();
    // } catch (e) {
    //   print(e);
  }
  // }

  downloadOneImage(String dropboxFile) async {
    notify(
        filePath: '',
        text1: 'Downloading',
        progress: 1,
        text2: '',
        sound: false);
    await downloadAndSaveToGallery(dropboxFile);
    notify(
        filePath: 'photos-redirect://',
        text1: 'Downloaded',
        progress: 100,
        text2: 'Download successful',
        sound: true);
  }

  downloadOnePDF(String dropboxFile) async {
    notify(
        filePath: '',
        text1: 'Downloading',
        progress: 1,
        text2: '',
        sound: false);
    var dio = Dio();
    String filePath;
    var fileName = "${DateTime.now().toString()}.pdf";
    if (Platform.isIOS) {
      var dir = await getApplicationDocumentsDirectory();
      filePath = '${dir.path}/$fileName';
    } else {
      var dir = await getExternalStorageDirectory();
      filePath = '${dir!.path}/$fileName';
    }
    if (await Permission.storage.request().isGranted) {
      try {
        await dio.download(dropboxFile, filePath,
            onReceiveProgress: (rec, total) {});
      } catch (e) {
        print(e);
      }
    } else {
      print('Permission not granted');
    }
    notify(
        filePath: "",
        text1: 'Downloaded',
        progress: 100,
        text2: 'Download successful',
        sound: true);
  }

  Future<void> downloadOnePDFWeb(String pdfUrl) async {
    // try {
    //   // Fetch the PDF from the given URL
    //   final http.Response response = await http.get(Uri.parse(pdfUrl));

    //   // Get the data as bytes
    //   final data = response.bodyBytes;

    //   // Encode the data in base64
    //   final base64data = base64Encode(data);

    //   // Create an AnchorElement with the PDF data
    //   final a =
    //       html.AnchorElement(href: 'data:application/pdf;base64,$base64data');

    //   // Set the download attribute for the anchor element
    //   a.download = 'download.pdf';

    //   // Trigger the download by clicking the AnchorElement
    //   a.click();

    //   // Remove the element afterward
    //   a.remove();
    // } catch (e) {
    //   print(e);
    // }
  }

  Future<void> downloadAndSaveToGallery(String url) async {
    var response = await Dio()
        .get(url, options: Options(responseType: ResponseType.bytes));

    try {
      Uint8List imageData = Uint8List.fromList(response.data);
      var result = await Gal.putImageBytes(imageData);
    } catch (e) {
      print(e);
    }
  }
}
