import 'package:dio/dio.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/bookings/photovault/file-manager-controller.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/models/dropboxFile.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

class PhotovaultController extends GetxController {
  List<DeliverableModel> deliverables = [];
  List<String> files = [];
  List<DropboxFileModel> dropboxFile = [];
  DeliverableModel? folderName;
  RxBool isLoading = false.obs;
  final notificationPush = FlutterLocalNotificationsPlugin();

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

  downloadImagesIOS(bookingid) async {
    var dio = Dio();
    var downloadLink = deliverables
        .where((element) => element.booking.id == bookingid)
        .first
        .downloadLink;
    launchUrl(Uri.parse(downloadLink!));
    var fileName = '${bookingid.toString()}_${DateTime.now().toString()}.zip';
    var dir = await getApplicationDocumentsDirectory();
    var filePath = '${dir.path}/$fileName';
    if (await Permission.storage.request().isGranted) {
      await dio.download(downloadLink, filePath,
          onReceiveProgress: (rec, total) {
        //show local notification
        final int progress = ((rec / total) * 100).toInt();
        if (progress == 0 ||
            progress == 25 ||
            progress == 50 ||
            progress == 75) {
          showNotification(
              progress: progress, rec: rec, total: total, sound: false);
        } else if (progress == 100) {
          successNotification(
              progress: progress, rec: rec, total: total, sound: true);
        }
      });

      //move file to downloads folder
    } else {
      //if permission is not granted
      print('Permission not granted');
    }
  }

  successNotification({int? progress, int? rec, int? total, bool? sound}) {
    return notificationPush.show(
      0,
      'Download complete',
      'Downloaded $progress%',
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
}
