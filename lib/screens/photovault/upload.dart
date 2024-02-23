import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/providers/upload.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:provider/provider.dart';

class UploadManagerScreen2 extends StatefulWidget {
  static const routeName = 'upload-screen-2';
  final int bookingId;
  final String folderName;
  final bool edit;
  const UploadManagerScreen2(
      {super.key,
      required this.bookingId,
      required this.folderName,
      required this.edit});

  @override
  State<UploadManagerScreen2> createState() => _UploadManagerScreenState();
}

class _UploadManagerScreenState extends State<UploadManagerScreen2>
    with SingleTickerProviderStateMixin {
  bool? blur = false;

  @override
  void initState() {
    super.initState();

    if (Provider.of<FileUploadProvider>(context, listen: false)
        .jobs
        .isNotEmpty) {
      var jobs = Provider.of<FileUploadProvider>(context, listen: false).jobs;

      if (jobs.isNotEmpty) {
        Iterable<Job> job = jobs.where(
          (element) => element.bookingId == widget.bookingId,
        );
        if (job.isNotEmpty) {
          job.first.uploadedFiles = [];
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(widget.edit == true ? 'Edit Photos' : 'Upload Photos'),
          centerTitle: false,
          leading: backButton(context),
        ),
        body: Container(
            padding: const EdgeInsets.only(
              top: 20,
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding,
            ),
            color: ColorConsts.kBackgroundColor,
            child: Consumer2<PhotoVaultP, FileUploadProvider>(builder: (context,
                PhotoVaultP photovault,
                FileUploadProvider uploadProvider,
                child) {
              return _buildPhotosToUploadTab(
                uploadProvider,
                photovault.files,
              );
            })));
  }

  Widget _buildPhotosToUploadTab(
    FileUploadProvider uploadProvider,
    List<String> snapshot,
  ) {
    List<Map> allFiles = [];
    int? pendingPhotos = 0;
    int? totalPhotos = 0;
    int? uploaded = 0;
    Job? job = uploadProvider.jobs.isNotEmpty
        ? uploadProvider.jobs
            .firstWhereOrNull((a) => a.bookingId == widget.bookingId)
        : null;

    if (job != null) {
      // Combine pending, uploaded, and snapshot files into a single list

      if (job.uploading == true && job.uloadingFile != null) {
        allFiles.add(
            {"isFile": true, "url": job.uloadingFile!.path, "loading": true});
      }
      allFiles.addAll(job.pendingFiles
          .map((file) => {"isFile": true, "url": file.path, "loading": true}));

      allFiles.addAll(job.uploadedFiles
          .map((file) => {"isFile": true, "url": file.path, "loading": false}));

      pendingPhotos = uploadProvider.jobs.isNotEmpty
          ? (job != null ? job.pendingFiles.length : 0)
          : 0;
    }
    snapshot.forEach((element) {
      allFiles.add({
        "isFile": false,
        "url": element,
      });
    });
    totalPhotos = allFiles.length;
    uploaded =
        (totalPhotos - pendingPhotos) < 0 ? 0 : totalPhotos - pendingPhotos;

    return SingleChildScrollView(
      child: Column(
        children: [
          Text(
              '$totalPhotos Images total,$pendingPhotos uploading, $uploaded uploaded'),
          const SizedBox(
            height: 30,
          ),
          GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: allFiles.length + 1,
            shrinkWrap: true,
            gridDelegate: //auto increase the main axis count
                const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 300,
              childAspectRatio: 1 / 1,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
            ),
            itemBuilder: (context, index) {
              return SizedBox();
              // if (index == 0) {
              //   //if the porttfolio is more then 10 do not show the add button
              //   return UploadPhotosButton(
              //     context,
              //     (() => {
              //           EasyLoading.show(status: 'Adding Files to Upload'),
              //           ImagePicker()
              //               .pickMultiImage(imageQuality: 50)
              //               .then((value) async => {
              //                     //check if there is a job with the booking id
              //                     if (uploadProvider.jobs.any((element) =>
              //                         element.bookingId == widget.bookingId))
              //                       {
              //                         //add the files to the job
              //                         uploadProvider.addFilesToJob(
              //                             widget.bookingId, value),
              //                       }
              //                     else
              //                       {
              //                         //create a new job
              //                         uploadProvider
              //                             .createJob(widget.bookingId),
              //                         //add the files to the job
              //                         uploadProvider.addFilesToJob(
              //                             widget.bookingId, value)
              //                       },

              //                     await uploadProvider
              //                         .uploadFiles(widget.bookingId),
              //                   }),
              //           EasyLoading.dismiss(),
              //         }),
              //   );
              // }
            },
          )
        ],
      ),
    );
  }
}
