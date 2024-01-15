import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/models/dropboxFile.dart';

class PhotoVaultP with ChangeNotifier {
  List<DeliverableModel> _deliverables = [];
  List<String> _files = [];
  bool isloading = false;
  bool _isFileloading = false;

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

  Future getDeliverables() async {
    isloading = true;
    PhotovaultBackend photovaultBackend = PhotovaultBackend();
    List<DeliverableModel> deliverables = await photovaultBackend.getFolders();
    _deliverables = deliverables;
    isloading = false;
    notifyListeners();
  }

  //add item to _files
  void addFileToFiles(String value) {
    _files.add(value);
    notifyListeners();
  }

  //get files for a deliverable
  Future<void> getFiles(int deliverable) async {
    isloading = true;
    PhotovaultBackend photovaultBackend = PhotovaultBackend();
    List<DropboxFileModel> files =
        await photovaultBackend.getPictures(deliverable);
    _files = files.map((e) => e.file ?? '').toList();
    isloading = false;
    notifyListeners();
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
}
