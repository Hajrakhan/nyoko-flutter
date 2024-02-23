import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/models/dropboxFile.dart';
import 'package:nyoko/providers/upload.dart';
import 'package:provider/provider.dart';

class PhotoVaultP with ChangeNotifier {
  List<DeliverableModel> _deliverables = [];
  List<String> _files = [];
  List<DropboxFileModel> dropboxFile = [];
  PhotovaultBackend photovaultBackend = PhotovaultBackend();

  bool isloading = false;
  bool _isFileloading = false;
  DeliverableModel? folderName;

  List<DeliverableModel> get deliverables => _deliverables;
  List<String> get files => _files;
  // bool get isloading => _isloading;
  bool get isFilesloading => _isFileloading;

  void setDeliverables(List<DeliverableModel> value) {
    _deliverables = value;
    notifyListeners();
  }

  void setFiles(List<String> value) {
    _files = value;
    notifyListeners();
  }

  void addDeliverable(DeliverableModel value) {
    _deliverables.add(value);
    notifyListeners();
  }

  void addFile(String value, String folderName) {
    _files.add(value);
    notifyListeners();
  }

  void removeDeliverable(DeliverableModel value) {
    _deliverables.remove(value);
    notifyListeners();
  }

  void removeFile(String value) {
    _files.remove(value);
    notifyListeners();
  }

  void updateDeliverable(DeliverableModel value) {
    _deliverables.remove(value);
    _deliverables.add(value);
    notifyListeners();
  }

  void updateFile(String value) {
    _files.remove(value);
    _files.add(value);
    notifyListeners();
  }

  void clearDeliverables() {
    _deliverables = [];
    notifyListeners();
  }

  void clearFiles() {
    _files = [];
    notifyListeners();
  }

  void addDeliverables(List<DeliverableModel> value) {
    _deliverables.addAll(value);
    notifyListeners();
  }

  void addFiles(List<String> value) {
    _files.addAll(value);
    notifyListeners();
  }

  Future getDeliverables(bookingId) async {
    isloading = true;
    PhotovaultBackend photovaultBackend = PhotovaultBackend();
    List<DeliverableModel> deliverables = await photovaultBackend.getFolders();
    _deliverables = deliverables;
    folderName =
        deliverables.where((element) => element.booking.id == bookingId).first;
    await getFiles(bookingId);
    isloading = false;
    notifyListeners();
  }

  //add item to _files
  void addFileToFiles(String value) {
    _files.add(value);
    notifyListeners();
  }

  //get files for a deliverable
  Future<void> getFiles(int bookingId) async {
    isloading = true;
    PhotovaultBackend photovaultBackend = PhotovaultBackend();
    List<DropboxFileModel> files =
        await photovaultBackend.getPictures(bookingId);
    FileUploadProvider fileUploadProvider = FileUploadProvider();
    if (fileUploadProvider.jobs.isNotEmpty) {
      Iterable<Job> job = fileUploadProvider.jobs.where(
        (element) => element.bookingId == bookingId,
      );
      if (job.isNotEmpty) {
        job.first.uploadedFiles = [];
      }
    }
    dropboxFile = files;
    notifyListeners();

    _files = files.map((e) => e.file ?? '').toList();
    isloading = false;
  }

  //make a new deliverable
  Future<int> makeDeliverable(int bookingId) async {
    PhotovaultBackend photovaultBackend = PhotovaultBackend();
    int status = await photovaultBackend.makeDeliveryFolder(bookingId);
    return status;
  }

  //get download link
  Future<String> getDownloadLink(int bookingId) async {
    PhotovaultBackend photovaultBackend = PhotovaultBackend();
    String link = await photovaultBackend.downloadFilesUrl(bookingId);
    return link;
  }

  //upload a file
  Future uploadFile(int bookingId, String file) async {
    PhotovaultBackend photovaultBackend = PhotovaultBackend();
    int status = await photovaultBackend.uploadFileToDropbox(bookingId, file);
    for (var element in deliverables) {
      if (element.booking.id == bookingId) {
        element.totalFiles = element.totalFiles! + 1;
      }
    }
    return status;
  }

  //delete the portfolio
  Future<void> deleteFile(int deliverableId, int? fileId) async {
    await PhotovaultBackend.deleteFile(deliverableId, fileId).then((value) => {
          if (value == 200)
            {
              print(value)
              // removePortfolio(id.toString())
            }
        });
  }
}
