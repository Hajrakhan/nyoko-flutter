import 'package:get/get.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/bookings/photovault/file-manager-controller.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/models/dropboxFile.dart';
import 'package:nyoko/providers/upload.dart';

class PhotovaultController extends GetxController {
  List<DeliverableModel> deliverables = [];
  List<String> files = [];
  List<DropboxFileModel> dropboxFile = [];
  DeliverableModel? folderName;
  RxBool isLoading = false.obs;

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
    isLoading.value = true;
    PhotovaultBackend photovaultBackend = PhotovaultBackend();
    dropboxFile = await photovaultBackend.getPictures(bookingId);
    FileUploadProvider fileUploadProvider = FileUploadProvider();
    if (fileUploadProvider.jobs.isNotEmpty) {
      Iterable<Job> job = fileUploadProvider.jobs.where(
        (element) => element.bookingId == bookingId,
      );
      if (job.isNotEmpty) {
        job.first.uploadedFiles = [];
      }
    }

    files = dropboxFile.map((e) => e.file ?? '').toList();

    isLoading.value = false;
  }
}
