import 'dart:io';
import 'dart:ui';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/providers/upload.dart';
import 'package:nyoko/screens/photovault/viewPicture.dart';
import 'package:nyoko/screens/photovault/widgets/imageShow.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';

class UploadManagerScreen extends StatefulWidget {
  final int bookingId;
  final String folderName;
  final String bookingStatus;
  const UploadManagerScreen(
      {super.key,
      required this.bookingId,
      required this.folderName,
      required this.bookingStatus});

  @override
  State<UploadManagerScreen> createState() => _UploadManagerScreenState();
}

class _UploadManagerScreenState extends State<UploadManagerScreen>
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
    String? error;
    bool? isError;
    return Scaffold(
        appBar: AppBar(
          title: Text(widget.bookingStatus != 'Confirmed'
              ? 'Edit Photos'
              : 'Upload Photos'),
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
            child: Consumer2<PhotoVaultP, FileUploadProvider>(
              builder: (context, PhotoVaultP value,
                  FileUploadProvider uploadProvider, child) {
                List<Map> allFiles = [];
                int? pendingPhotos = 0;
                int? totalPhotos = 0;
                int? uploaded = 0;
                Job? job = uploadProvider.jobs.isNotEmpty
                    ? uploadProvider.jobs.firstWhereOrNull(
                        (a) => a.bookingId == widget.bookingId)
                    : null;

                if (job != null) {
                  // Combine pending, uploaded, and snapshot files into a single list

                  if (job.uploading == true && job.uloadingFile != null) {
                    allFiles.add({
                      "isFile": true,
                      "url": job.uloadingFile!.path,
                    });
                  }
                  allFiles.addAll(job.pendingFiles.map((file) => {
                        "isFile": true,
                        "url": file.path,
                      }));

                  pendingPhotos = uploadProvider.jobs.isNotEmpty
                      ? (job != null ? job.pendingFiles.length : 0)
                      : 0;
                }
                value.dropboxFile.forEach((element) {
                  allFiles.add({
                    "id": element.id,
                    "isFile": false,
                    "url": element.file,
                  });
                });
                totalPhotos = allFiles.length;
                uploaded = (totalPhotos - pendingPhotos) < 0
                    ? 0
                    : totalPhotos - pendingPhotos;
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      // ignore: unnecessary_null_comparison
                      error != null
                          ? Container(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InfoWidget(
                                content: error!,
                                type: isError == true
                                    ? AppString.error
                                    : AppString.success,
                              ),
                            )
                          : const SizedBox.shrink(),
                      Text(
                          '$totalPhotos Images total,$pendingPhotos uploading, $uploaded uploaded'),
                      const SizedBox(
                        height: 30,
                      ),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: allFiles.length + 1,
                        padding: const EdgeInsets.only(top: 10),
                        gridDelegate: //auto increase the main axis count
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 300,
                          childAspectRatio: 1 / 1,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                        ),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return uploadPhotosButton(uploadProvider);
                          }
                          return GestureDetector(
                            onTap: () {
                              GoRouter.of(context).push(
                                  '/${'/${AppRoutes.viewPictureScreen}'}',
                                  extra: {
                                    "url": allFiles[index - 1]["url"]!,
                                    "fromFile": false,
                                  });
                            },
                            child: allFiles[index - 1]["isFile"] == true
                                ? fileShowWidget(
                                    url: allFiles[index - 1]['url'],
                                  )
                                : ImageShowElement(
                                    bookingStatus: widget.bookingStatus,
                                    deliverableId: value.folderName!.id,
                                    url: allFiles[index - 1]["url"]!,
                                    thumbnail: '',
                                    id: allFiles[index - 1]["id"].toString(),
                                  ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            )));
  }

  Widget uploadPhotosButton(uploadProvider) {
    return GestureDetector(
      onTap: () async {
        EasyLoading.show(status: 'Adding Files to Upload');
        bool? temp = await checkForPermissions(context);
        if (temp == true) {
          ImagePicker()
              .pickMultiImage(imageQuality: 100)
              .then((value) async => {
                    //check if there is a job with the booking id
                    if (uploadProvider.jobs.any(
                        (element) => element.bookingId == widget.bookingId))
                      {
                        //add the files to the job
                        uploadProvider.addFilesToJob(widget.bookingId, value),
                      }
                    else
                      {
                        //create a new job
                        uploadProvider.createJob(widget.bookingId),
                        //add the files to the job
                        uploadProvider.addFilesToJob(widget.bookingId, value)
                      },

                    await uploadProvider.uploadFiles(widget.bookingId),
                  });
        }
        EasyLoading.dismiss();
      },
      child: SizedBox(
        width: double.infinity,
        child: DottedBorder(
          color: ColorConsts.other,
          radius: const Radius.circular(AlignmentConstants.borderRadius),
          strokeWidth: 1,
          dashPattern: [3, 5],
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/icons/add.svg',
                  height: 26,
                  fit: BoxFit.fitWidth,
                  allowDrawingOutsideViewBox: true,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Upload photos',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ColorConsts.kHeadingsAndLogosColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: kFontFamily,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget fileShowWidget({
    String? url,
  }) {
    String filename = url!.split('/').last;

    if (filename.contains('?')) {
      filename = filename.split('?').first;
    }
    String fileType = filename.split('.').last;
    //remove ?raw=1 from the end of filetypes if they exist
    if (fileType.contains('?')) {
      fileType = fileType.split('?').first;
    }
    bool isImage =
        ['jpg', 'jpeg', 'png', 'gif'].contains(fileType.toLowerCase());

    return GestureDetector(
        onTap: (() => GoRouter.of(context!)
                .push('/${AppRoutes.viewPictureScreen}', extra: {
              "url": url,
              "fromFile": true,
            })),
        child: Stack(
          children: [
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 6.0, sigmaY: 6.0),
              child: Container(
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      width: 1.0, // Specify the width of the border
                    )),
                child: Image.file(
                  File(url),
                  height: 130,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              left: 9,
              right: 9,
              bottom: 40,
              child: Column(
                children: [
                  const Text(
                    '533kb/2mb',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 11,
                        fontFamily: kFontFamily,
                        fontWeight: FontWeight.w700,
                        color: ColorConsts.kBackgroundColor),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 50,
                        decoration: const BoxDecoration(
                            color: ColorConsts.kBackgroundColor,
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(
                                    AlignmentConstants.borderRadius),
                                bottomLeft: Radius.circular(
                                    AlignmentConstants.borderRadius))),
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                        ),
                      ),
                      Container(
                        width: 50,
                        decoration: BoxDecoration(
                            color: ColorConsts.kBodyTextColor,
                            borderRadius: const BorderRadius.only(
                                bottomRight: Radius.circular(
                                    AlignmentConstants.borderRadius),
                                topRight: Radius.circular(
                                    AlignmentConstants.borderRadius)),
                            border:
                                Border.all(color: ColorConsts.kBodyTextColor)),
                        padding: const EdgeInsets.symmetric(vertical: 3),
                      )
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
                bottom: 0,
                left: 0,
                child: Text(
                  url.split('/').last,
                  style: const TextStyle(
                    overflow: TextOverflow.ellipsis,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    fontFamily: kFontFamily,
                  ),
                ))
          ],
        ));
  }
}
