// import 'dart:io';

// import 'package:flutter/foundation.dart';
// import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:nyoko/Utils/functions/common_functions.dart';
// import 'package:nyoko/backend/photovault.dart';
// import 'package:nyoko/Utils/eliminated-functionality/photovault-controller.dart';
// import 'package:path/path.dart';

// class FileManagerController extends GetxController {
//   //this is a provider for file uploads it will have Queue of jobs to be uploaded which will be uploaded in the background
//   //A job is simmply diffrent for diffrent booking ids
//   //A job will have a list of files to be uploaded
//   //A job will have a list of files that have been uploaded
//   //A job will have a list of files that have failed to upload
//   //A job will have a list of files that are currently being uploaded
//   //A job will have a list of files that are waiting to be uploaded

//   RxList<Job> jobs = <Job>[].obs;
//   RxBool isError = false.obs;
//   RxString error = "".obs;
//   RxList<Map> allFiles = <Map>[].obs;
//   RxInt pendingPhotos = 0.obs;
//   RxInt uploaded = 0.obs;
//   reset() {
//     allFiles.value = [];
//     pendingPhotos.value = 0;
//     uploaded.value = 0;
//   }

//   void createJob(int bookingId) {
//     jobs.add(Job(bookingId: bookingId));
//   }

//   //remove a job
//   void removeJob(int bookingId) {
//     jobs.removeWhere((element) => element.bookingId == bookingId);
//   }

//   //add a file to a job
//   void addFileToJob(int bookingId, XFile file) {
//     jobs
//         .firstWhere((element) => element.bookingId == bookingId)
//         .addFileToUpload(file);
//   }

//   //remove a file from a job
//   void removeFileFromJob(int bookingId, XFile file) {
//     jobs
//         .firstWhere((element) => element.bookingId == bookingId)
//         .removeFileToUpload(file);
//   }

//   //add a list of files to a job
//   Future<void> addFilesToJob(
//     int bookingId,
//     List<XFile> files,
//   ) async {
//     final updatedFiles = <XFile>[];

//     for (XFile file in files) {
//       // Generate a unique name for the file
//       String name = CommonFunctions.generateUniquePhotoName(bookingId);
//       String dir = dirname(file.path);
//       String newName = join(dir, name);

//       if (kIsWeb) {
//         Uint8List fileBytes = await file.readAsBytes();
//         XFile newFile = XFile.fromData(
//           fileBytes,
//           name: name,
//           mimeType: file.mimeType,
//         );

//         updatedFiles.add(newFile);
//         print("is added to job");
//       } else {
//         // Rename the file
//         File newFile = File(file.path).renameSync(newName);

//         // Add the renamed file to the updatedFiles list
//         updatedFiles.add(XFile(newFile.path));
//       }
//     }

//     // Assign the updated files to the job

//     jobs
//         .firstWhere((element) => element.bookingId == bookingId)
//         .assignPendingFiles(updatedFiles);
//   }

//   //add a file to uploading files
//   void addFileUploading(int bookingId, XFile file) {
//     jobs
//         .firstWhere((element) => element.bookingId == bookingId)
//         .addFileUploading(file);
//   }

//   //remove a file from uploading files
//   void removeFileUploading(int bookingId, XFile file) {
//     jobs
//         .firstWhere((element) => element.bookingId == bookingId)
//         .removeFileUploading();
//   }

//   //add a file to uploaded files
//   void addFileUploaded(int bookingId, XFile file) {
//     jobs
//         .firstWhere((element) => element.bookingId == bookingId)
//         .addFileUploaded(file);
//   }

//   //add a file to failed files
//   void addFileFailed(int bookingId, XFile file) {
//     jobs
//         .firstWhere((element) => element.bookingId == bookingId)
//         .addFileFailed(file);
//   }

//   //get a job
//   Job getJob(int bookingId) {
//     return jobs.firstWhere((element) => element.bookingId == bookingId);
//   }

//   //get pending files
//   List<XFile> getPendingFiles(int bookingId) {
//     return jobs
//         .firstWhere((element) => element.bookingId == bookingId)
//         .pendingFiles;
//   }

//   //get uploaded files
//   List<XFile> getUploadedFiles(int bookingId) {
//     return jobs
//         .firstWhere((element) => element.bookingId == bookingId)
//         .uploadedFiles;
//   }

//   //get failed files
//   List<XFile> getFailedFiles(int bookingId) {
//     return jobs
//         .firstWhere((element) => element.bookingId == bookingId)
//         .failedFiles;
//   }

//   //queue a job
//   void queueJob(int bookingId) {
//     jobs.firstWhere((element) => element.bookingId == bookingId).completed =
//         false;
//   }

//   //unqueue a job
//   void unqueueJob(int bookingId) {
//     jobs.firstWhere((element) => element.bookingId == bookingId).completed =
//         true;
//   }

//   //uploading status
//   void setUploadingStatus(int bookingId, bool status) {
//     jobs.firstWhere((element) => element.bookingId == bookingId).uploading =
//         status;
//   }

//   //upload files
//   Future uploadFiles(int bookingId) async {
//     PhotovaultBackend photovaultBackend = PhotovaultBackend();
//     // Set the uploading status
//     setUploadingStatus(bookingId, true);
//     // Get the job
//     Job job = jobs.firstWhere((element) => element.bookingId == bookingId);
//     //send silent notification for the upload progress

//     // Get the pending files
//     List<XFile> pendingFiles =
//         List.from(job.pendingFiles); // Create a copy of the list
//     try {
//       // Loop through the files and upload them
//       PhotovaultController photovaultController =
//           Get.put(PhotovaultController());
//       for (XFile file in pendingFiles) {
//         // Upload the file
//         // Add the file to uploading files
//         addFileUploading(bookingId, file);
//         // Upload the file
//         int status;
//         if (!kIsWeb) {
//           status =
//               await photovaultBackend.uploadFileToDropbox(bookingId, file.path);
//         } else {
//           Uint8List imageBytes = await file.readAsBytes();
//           status = await photovaultBackend.uploadFileToDropboxFromWeb(
//               bookingId, imageBytes);
//         }
//         // If the upload was successful
//         if (status == 200) {
//           // Add the file to uploaded files
//           addFileUploaded(bookingId, file);
//         } else {
//           // Add the file to failed files
//           addFileFailed(bookingId, file);
//         }
//         // Remove the file from uploading files
//         // removeFileUploading(bookingId, file);
//         setUploadingStatus(bookingId, false);

//         // photovaultController.getFiles(bookingId);
//         photovaultController.setVariables(bookingId);

//         // Send a notification for the upload progress
//       }
//       // Unqueue the job
//       unqueueJob(bookingId);
//       //can i call anothrt provider from here
//       //call photovault provider and refresh the files

//       // photoVaultP.getDeliverables();
//       // Send a notification for the upload progress
//     } catch (e) {
//       // Handle the exception here
//       print('Error occurred: $e');
//       // Reset the uploading status
//       setUploadingStatus(bookingId, false);
//     }
//     setUploadingStatus(bookingId, false);
//   }
// }

// //job model
// class Job {
//   int bookingId;
//   bool uploading = false;
//   bool completed = false;
//   XFile? uloadingFile;
//   List<XFile> pendingFiles = [];
//   List<XFile> uploadedFiles = [];
//   List<XFile> failedFiles = [];
//   Job({required this.bookingId});

//   //methods
//   //assign a list to pending files
//   void assignPendingFiles(List<XFile> files) {
//     pendingFiles = files;
//   }

//   //add a file to pending files
//   void addFileToUpload(XFile file) {
//     pendingFiles.add(file);
//   }

//   //remove a file from pending files
//   void removeFileToUpload(XFile file) {
//     pendingFiles.remove(file);
//   }

//   //add a file to uploaded files
//   void addFileUploaded(XFile file) {
//     uploadedFiles.add(file);
//   }

//   //add a file to failed files

//   void addFileFailed(XFile file) {
//     failedFiles.add(file);
//   }

//   //add a file to uploading files
//   void addFileUploading(XFile file) {
//     pendingFiles.remove(file);
//     uloadingFile = file;
//   }

//   //remove a file from uploading files
//   void removeFileUploading() {
//     uloadingFile = null;
//   }

//   //manage the uploading status
//   void setUploadStatus(bool status) {
//     uploading = status;
//   }

//   //manage the completed status
//   void setCompletedStatus(bool status) {
//     completed = status;
//   }
// }
