import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:nyoko/backend/photovault.dart';

class FileUploadProvider with ChangeNotifier {
  //this is a provider for file uploads it will have Queue of jobs to be uploaded which will be uploaded in the background
  //A job is simmply diffrent for diffrent booking ids
  //A job will have a list of files to be uploaded
  //A job will have a list of files that have been uploaded
  //A job will have a list of files that have failed to upload
  //A job will have a list of files that are currently being uploaded
  //A job will have a list of files that are waiting to be uploaded

  List<Job> _jobs = [];

  List<Job> get jobs => _jobs;

  //create a new job
  void createJob(int bookingId) {
    _jobs.add(Job(bookingId: bookingId));
    notifyListeners();
  }

  //remove a job
  void removeJob(int bookingId) {
    _jobs.removeWhere((element) => element.bookingId == bookingId);
    notifyListeners();
  }

  //add a file to a job
  void addFileToJob(int bookingId, XFile file) {
    _jobs
        .firstWhere((element) => element.bookingId == bookingId)
        .addFileToUpload(file);
    notifyListeners();
  }

  //remove a file from a job
  void removeFileFromJob(int bookingId, XFile file) {
    _jobs
        .firstWhere((element) => element.bookingId == bookingId)
        .removeFileToUpload(file);
    notifyListeners();
  }

  //add a list of files to a job
  void addFilesToJob(int bookingId, List<XFile> files) {
    _jobs
        .firstWhere((element) => element.bookingId == bookingId)
        .assignPendingFiles(files);
    notifyListeners();
  }

  //add a file to uploading files
  void addFileUploading(int bookingId, XFile file) {
    _jobs
        .firstWhere((element) => element.bookingId == bookingId)
        .addFileUploading(file);
    notifyListeners();
  }

  //remove a file from uploading files
  void removeFileUploading(int bookingId, XFile file) {
    _jobs
        .firstWhere((element) => element.bookingId == bookingId)
        .removeFileUploading();
    notifyListeners();
  }

  //add a file to uploaded files
  void addFileUploaded(int bookingId, XFile file) {
    _jobs
        .firstWhere((element) => element.bookingId == bookingId)
        .addFileUploaded(file);
    notifyListeners();
  }

  //add a file to failed files
  void addFileFailed(int bookingId, XFile file) {
    _jobs
        .firstWhere((element) => element.bookingId == bookingId)
        .addFileFailed(file);
    notifyListeners();
  }

  //get a job
  Job getJob(int bookingId) {
    return _jobs.firstWhere((element) => element.bookingId == bookingId);
  }

  //get pending files
  List<XFile> getPendingFiles(int bookingId) {
    return _jobs
        .firstWhere((element) => element.bookingId == bookingId)
        .pendingFiles;
  }

  //get uploaded files
  List<XFile> getUploadedFiles(int bookingId) {
    return _jobs
        .firstWhere((element) => element.bookingId == bookingId)
        .uploadedFiles;
  }

  //get failed files
  List<XFile> getFailedFiles(int bookingId) {
    return _jobs
        .firstWhere((element) => element.bookingId == bookingId)
        .failedFiles;
  }

  //queue a job
  void queueJob(int bookingId) {
    _jobs.firstWhere((element) => element.bookingId == bookingId).completed =
        false;
    notifyListeners();
  }

  //unqueue a job
  void unqueueJob(int bookingId) {
    _jobs.firstWhere((element) => element.bookingId == bookingId).completed =
        true;
    notifyListeners();
  }

  //upload files
  Future uploadFiles(int bookingId) async {
    PhotovaultBackend photovaultBackend = PhotovaultBackend();

    //get the job
    Job job = _jobs.firstWhere((element) => element.bookingId == bookingId);
    //get the pending files
    List<XFile> pendingFiles = job.pendingFiles;
    //loop through the files and upload them
    for (XFile file in pendingFiles) {
      //upload the file
      //add the file to uploading files
      addFileUploading(bookingId, file);
      //upload the file
      int status =
          await photovaultBackend.uploadFileToDropbox(bookingId, file.path);
      //if the upload was successful
      if (status == 200) {
        //add the file to uploaded files
        addFileUploaded(bookingId, file);
      } else {
        //add the file to failed files
        addFileFailed(bookingId, file);
      }

      //remove the file from uploading files
      removeFileUploading(bookingId, file);
    }
    //unqueue the job
    unqueueJob(bookingId);
  }
}

//job model
class Job {
  int bookingId;
  bool completed = false;
  XFile? uloadingFile;
  List<XFile> pendingFiles = [];
  List<XFile> uploadedFiles = [];
  List<XFile> failedFiles = [];
  Job({required this.bookingId});

  //methods
  //assign a list to pending files
  void assignPendingFiles(List<XFile> files) {
    pendingFiles = files;
  }

  //add a file to pending files
  void addFileToUpload(XFile file) {
    pendingFiles.add(file);
  }

  //remove a file from pending files
  void removeFileToUpload(XFile file) {
    pendingFiles.remove(file);
  }

  //add a file to uploaded files
  void addFileUploaded(XFile file) {
    uploadedFiles.add(file);
  }

  //add a file to failed files

  void addFileFailed(XFile file) {
    failedFiles.add(file);
  }

  //add a file to uploading files
  void addFileUploading(XFile file) {
    pendingFiles.remove(file);
    uloadingFile = file;
  }

  //remove a file from uploading files
  void removeFileUploading() {
    uloadingFile = null;
  }
}
