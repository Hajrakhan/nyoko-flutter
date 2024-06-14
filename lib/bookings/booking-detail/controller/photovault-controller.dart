import 'dart:typed_data';
import 'dart:io';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:gal/gal.dart';
import 'package:get/get.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:image_picker/image_picker.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/bookings/photovault/file-manager-controller.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/models/dropboxFile.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:workmanager/workmanager.dart';

class PhotovaultController extends GetxController {
  List<DeliverableModel> deliverables = [];
  List<String> files = [];
  RxString link = "".obs;
  List<DropboxFileModel> dropboxFile = [];
  DeliverableModel? folderName;

  RxBool isLoading = false.obs;
  final notificationPush = FlutterLocalNotificationsPlugin();
  String downloadImage =
      "https://ucee38c67402d5c0a083fdeba4a7.dl.dropboxusercontent.com/cd/0/inline/CUvOhRo1IvD6-JXXsjsR0nMYEDdo7KSLAnqtnNPZAgOsJLaCTZsyXHaSRfz69T9BGLLovKRwThgDoNGam6xyK_KPKKWnmtuVLTzWB2SZ9jUB5kLmbkG7v2mfnSQj0J0CUmPHwN5vB1iGanePcXDfAH_F/file#";
  FileManagerController filerManagerController =
      Get.put(FileManagerController());
  @override
  void onInit() {
    super.onInit();
  }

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

    print(filerManagerController.allFiles.value);

    filerManagerController.allFiles.refresh();
  }

  Future getDeliverables(bookingId) async {
    isLoading.value = true;
    PhotovaultBackend photovaultBackend = PhotovaultBackend();
    deliverables = await photovaultBackend.getFolders();
    folderName =
        deliverables.where((element) => element.booking.id == bookingId).first;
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
    EasyLoading.show(status: 'Adding Files to Upload');
    bool? temp = await checkForPermissions(context);
    if (temp == true) {
      ImagePicker().pickMultiImage(imageQuality: 100).then((value) async => {
            //check if there is a job with the booking id
            if (filerManagerController.jobs
                .any((element) => element.bookingId == bookingId))
              {
                //add the files to the job
                filerManagerController.addFilesToJob(bookingId, value),
                setVariables(bookingId),
              }
            else
              {
                //create a new job
                filerManagerController.createJob(bookingId),
                //add the files to the job
                filerManagerController.addFilesToJob(bookingId, value),
                setVariables(bookingId),
              },

            await filerManagerController.uploadFiles(bookingId),
          });
      setVariables(bookingId);
    }
    EasyLoading.dismiss();
  }

  Future<void> downloadImagesIOS(bookingId, token) async {
    // await dotenv.load(fileName: '.env');
    // PhotovaultBackend photovaultBackend = PhotovaultBackend();
    notificationPush.initialize(const InitializationSettings(),
        onDidReceiveNotificationResponse:
            (NotificationResponse notificationResponse) async {
      if (Platform.isIOS) {
        String _url = "photos-redirect://";
        launchUrl(Uri.parse(_url));
      }
    });
    // dropboxFile = await photovaultBackend.getPictures(bookingId, token: token);
    var dio = Dio();
    notify(
        text1: 'Downloading started',
        progress: 1,
        text2: 'Downloading files',
        sound: true);
    final requestGranted = await Gal.requestAccess(toAlbum: true);
    for (int i = 0; i < dropboxFile.length; i++) {
      try {
        downloadAndSaveToGallery(dropboxFile[i].file!);
        // try {
        //   final result = await ImageGallerySaver.saveImage(
        //       Uint8List.fromList(response.data),
        //       quality: 100,
        //       name: dropboxFile[i].name);
        //   print('Save result: $result');
        // } catch (e) {
        //   print('Error saving image $i: $e');
        // }
        notify(
            text1: 'Downloading files',
            progress: i + 1,
            text2: 'Downloaded $i of ${dropboxFile.length}',
            sound: i == dropboxFile.length ? true : false);
      } catch (e, stackTrace) {
        print("Error saving image: $e");
        print(stackTrace);
      }
    }
  }

  downloadOneImage(String dropboxFile) async {
    await downloadAndSaveToGallery(dropboxFile);
    notify(
        text1: 'Downloaded',
        progress: 100,
        text2: 'Download Successful',
        sound: true);
  }

  Future<void> downloadAndSaveToGallery(String url) async {
    var response = await Dio()
        .get(url, options: Options(responseType: ResponseType.bytes));
    try {
      Uint8List imageData = Uint8List.fromList(response.data);
      var result = await Gal.putImageBytes(imageData);
    } catch (e) {}
  }

  notify({String? text1, String? text2, int? progress, bool? sound}) {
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
        payload: '123');
  }

  downloadImagesIOS12(bookingid) async {
    var dio = Dio();
    var downloadLink = deliverables
        .where((element) => element.booking.id == bookingid)
        .first
        .downloadLink;
    Set<int> milestones = {0, 25, 50, 75};
    launchUrl(Uri.parse(downloadLink!));
    var fileName = '${bookingid.toString()}_${DateTime.now().toString()}.zip';
    var dir = await getApplicationDocumentsDirectory();
    var filePath = '${dir.path}/$fileName';
    if (await Permission.storage.request().isGranted) {
      await dio.download(downloadLink, filePath,
          onReceiveProgress: (rec, total) {
        //show local notification
        final int progress = ((rec / total) * 100).toInt();

        if (milestones.contains(progress)) {
          if (progress == 0) {
            showNotification(
              progress: 1,
              rec: rec,
              total: total,
              sound: true,
            );
          } else {
            showNotification(
                progress: progress, rec: rec, total: total, sound: false);
          }
          milestones.remove(progress);
        } else if (progress == 100) {
          successNotification(
              filePath: filePath,
              text: 'Download complete',
              progress: progress,
              text2: 'You can view your photos by clicking here',
              rec: rec,
              total: total,
              sound: true);
        }
      });

      //move file to downloads folder
    } else {
      //if permission is not granted
      print('Permission not granted');
    }
  }

  successNotification(
      {String? text,
      String? text2,
      int? progress,
      int? rec,
      int? total,
      required String filePath,
      bool? sound}) {
    return notificationPush.show(
      0,
      text,
      text2,
      NotificationDetails(
        iOS: const DarwinNotificationDetails(presentSound: true),
        android: AndroidNotificationDetails(
          'channel id',
          'channel NAME',
          priority: Priority.high,
          importance: Importance.max,
          ongoing: false,
          //show progress bar
          showProgress: false,
          progress: progress!,
          maxProgress: 100,
        ),
      ),
      payload: filePath,
    );
  }

  showNotification({int? progress, int? rec, int? total, bool? sound}) {
    return notificationPush.show(
      0,
      'Downloading files',
      'Downloaded $progress% (${rec! ~/ 1024}KB / ${total! ~/ 1024}KB)',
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
          maxProgress: 100,
        ),
      ),
    );
  }

  downloadImages(bookingid) async {
    var dio = Dio();
    var downloadLink = deliverables
        .where((element) => element.booking.id == bookingid)
        .first
        .downloadLink;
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

  void startBackgroundDownload(int bookingId) {
    final LocalStorage storage = LocalStorage('nyoko');
    final token = storage.getItem('token');
    Workmanager()
        .registerOneOffTask("fetchBackground", "downloadImages${DateTime.now}",
            constraints: Constraints(
              networkType: NetworkType.connected,
            ),
            initialDelay: Duration.zero,
            inputData: {"bookingId": bookingId, 'token': token});
  }
}
