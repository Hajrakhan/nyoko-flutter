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
import 'package:nyoko/providers/upload.dart';
import 'package:nyoko/screens/photovault/viewPicture.dart';
import 'package:nyoko/screens/photovault/widgets/file.dart';
import 'package:nyoko/screens/profile/widgets/p_upload_btn.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

class UploadManagerScreen extends StatefulWidget {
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

    // Provider.of<PhotoVaultP>(context, listen: false).setFiles([]);
    Provider.of<PhotoVaultP>(context, listen: false).getFiles(widget.bookingId);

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
    return Scaffold(
        appBar: AppBar(
          title: const Text('Upload Photos'),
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
              return _buildPhotosToUploadTab(uploadProvider, photovault.files);
            })));
  }

  Widget _buildPhotosToUploadTab(
      FileUploadProvider uploadProvider, List<String> snapshot) {
    Job? job = uploadProvider.jobs.isNotEmpty
        ? uploadProvider.jobs
            .firstWhereOrNull((a) => a.bookingId == widget.bookingId)
        : null;
    int? totalPhotos =
        snapshot.length + (job != null ? job.uploadedFiles.length : 0);
    int? pendingPhotos = uploadProvider.jobs.isNotEmpty
        ? (job != null ? job.pendingFiles.length : 0)
        : 0;
    int? uploaded =
        (totalPhotos - pendingPhotos) < 0 ? 0 : totalPhotos - pendingPhotos;
    return SingleChildScrollView(
      child: Column(
        children: [
          Text(
              '$totalPhotos Images total,$pendingPhotos uploading, $uploaded uploaded'),
          widget.showUploadButton
              ? GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: uploadProvider.jobs.isNotEmpty
                      ? job != null
                          ? job!.pendingFiles.length + 1
                          : 1
                      : 1,
                  padding: const EdgeInsets.only(top: 33),
                  gridDelegate: //auto increase the main axis count
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 300,
                    childAspectRatio: 1 / 1,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                  ),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      //if the porttfolio is more then 10 do not show the add button
                      return UploadPhotosButton(
                        context,
                        (() => {
                              EasyLoading.show(
                                  status: 'Adding Files to Upload'),
                              ImagePicker()
                                  .pickMultiImage(imageQuality: 50)
                                  .then((value) async => {
                                        //check if there is a job with the booking id
                                        if (uploadProvider.jobs.any((element) =>
                                            element.bookingId ==
                                            widget.bookingId))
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
                    return FileShowWidget(
                        isFile: true,
                        url: uploadProvider.jobs
                            .firstWhere((element) =>
                                element.bookingId == widget.bookingId)
                            .pendingFiles[index - 1]
                            .path,
                        context: context,
                        loading: true);
                    // Display the first list
                  },
                )
              : SizedBox(),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: uploadProvider.jobs.isNotEmpty
                ? job != null
                    ? uploadProvider.jobs
                        .firstWhere(
                            (element) => element.bookingId == widget.bookingId)
                        .uploadedFiles
                        .length
                    : 0
                : 0,
            padding: const EdgeInsets.only(top: 33),
            gridDelegate: //auto increase the main axis count
                const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 300,
              childAspectRatio: 1 / 1,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
            ),
            itemBuilder: (context, index) {
              return FileShowWidget(
                  isFile: true,
                  url: uploadProvider.jobs
                      .firstWhere(
                          (element) => element.bookingId == widget.bookingId)
                      .uploadedFiles[index]
                      .path,
                  context: context,
                  loading: false);
              // Display the first list
            },
          ),
          GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: snapshot.length,
            shrinkWrap: true,
            gridDelegate: //auto increase the main axis count
                const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 300,
              childAspectRatio: 1 / 1,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
            ),
            itemBuilder: (context, index) {
              return FileShowWidget(
                  isFile: false, url: snapshot[index], context: context);
            },
          )
        ],
      ),
    );
  }

  Widget UploadManagerPhotoElement(
      {String? url, bool? loading, List<XFile>? files, XFile? file}) {
    return GestureDetector(
      onTap: () {
        PersistentNavBarNavigator.pushNewScreen(context,
            withNavBar: false,
            screen: ViewPictureScreen(
              url: file!.path,
              fromFile: true,
            ));
      },
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            child: ImageFiltered(
              imageFilter: loading == true
                  ? ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0)
                  : ImageFilter.blur(sigmaX: 0.0, sigmaY: 0.0),
              child: Container(
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.0)),
                child: Image.file(
                  File(url!),
                  fit: BoxFit.fitHeight,
                  height: 164,
                ),
              ),
            ),
          ),
          loading == true
              ? Positioned(
                  left: 9,
                  right: 9,
                  bottom: 10,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: ColorConsts.kBackgroundColor,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 5,
                    ),
                  ),
                )
              : const SizedBox(),
          loading == true
              ? Positioned(
                  left: 9,
                  right: 9,
                  bottom: 27,
                  child: Container(
                    child: const Text(
                      '533kb/2mb',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 10,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w600,
                          color: ColorConsts.kBackgroundColor),
                    ),
                  ),
                )
              : const SizedBox(),
          loading == true
              ? Positioned(
                  left: 9,
                  right: 80,
                  bottom: 10,
                  child: Container(
                    decoration: BoxDecoration(
                        color: ColorConsts.kBodyTextColor,
                        borderRadius: BorderRadius.circular(
                            AlignmentConstants.borderRadius),
                        border: Border.all(color: ColorConsts.kBodyTextColor)),
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                    ),
                  ))
              : const SizedBox()
        ],
      ),
    );
  }
}
