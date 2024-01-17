import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/upload.dart';
import 'package:nyoko/screens/photovault/viewPicture.dart';
import 'package:nyoko/screens/photovault/widgets/file.dart';
import 'package:nyoko/screens/profile/widgets/p_upload_btn.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

class UploadManagerScreen extends StatefulWidget {
  static const routeName = 'upload-screen';
  final int bookingId;
  final String folderName;
  final bool showUploadButton;
  const UploadManagerScreen(
      {super.key,
      required this.bookingId,
      required this.folderName,
      required this.showUploadButton});

  @override
  State<UploadManagerScreen> createState() => _UploadManagerScreenState();
}

class _UploadManagerScreenState extends State<UploadManagerScreen>
    with SingleTickerProviderStateMixin {
  bool? blur = false;

  @override
  void initState() {
    super.initState();

    // Provider.of<PhotoVaultP>(context, listen: false).getFiles(widget.bookingId);

    if (Provider.of<FileUploadProvider>(context, listen: false)
        .jobs
        .isNotEmpty) {
      var jobs = Provider.of<FileUploadProvider>(context, listen: false).jobs;

      if (jobs.isNotEmpty) {
        Iterable<Job> job = jobs.where(
          (element) => element.bookingId == widget.bookingId,
        );
        if (job.length != 0) {
          job.first.uploadedFiles = [];
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();

    return Scaffold(
        appBar: AppBar(
          title: Text(isPhotographer ? 'Upload Photos' : 'View Photos'),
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
                  uploadProvider, photovault.files, isPhotographer);
            })));
  }

  Widget _buildPhotosToUploadTab(FileUploadProvider uploadProvider,
      List<String> snapshot, isPhotographer) {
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
            itemCount: isPhotographer ? allFiles.length + 1 : allFiles.length,
            shrinkWrap: true,
            gridDelegate: //auto increase the main axis count
                const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 300,
              childAspectRatio: 1 / 1,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
            ),
            itemBuilder: (context, index) {
              if (index == 0 && isPhotographer) {
                //if the porttfolio is more then 10 do not show the add button
                return UploadPhotosButton(
                  context,
                  (() => {
                        EasyLoading.show(status: 'Adding Files to Upload'),
                        ImagePicker()
                            .pickMultiImage(imageQuality: 50)
                            .then((value) async => {
                                  //check if there is a job with the booking id
                                  if (uploadProvider.jobs.any((element) =>
                                      element.bookingId == widget.bookingId))
                                    {
                                      //add the files to the job
                                      uploadProvider.addFilesToJob(
                                          widget.bookingId, value),
                                    }
                                  else
                                    {
                                      //create a new job
                                      uploadProvider
                                          .createJob(widget.bookingId),
                                      //add the files to the job
                                      uploadProvider.addFilesToJob(
                                          widget.bookingId, value)
                                    },

                                  await uploadProvider
                                      .uploadFiles(widget.bookingId),
                                }),
                        EasyLoading.dismiss(),
                      }),
                );
              }
              return isPhotographer
                  ? FileShowWidget(
                      context: context,
                      loading: allFiles[index - 1]["loading"],
                      url: allFiles[index - 1]['url'],
                      isFile: allFiles[index - 1]['isFile'])
                  : FileShowWidget(
                      context: context,
                      loading: allFiles[index]["loading"],
                      url: allFiles[index]['url'],
                      isFile: allFiles[index]['isFile']);
            },
          )
        ],
      ),
    );
  }
}
