import 'dart:io';
import 'dart:ui';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/Utils/consts/tab_bar_properties.dart';
import 'package:nyoko/providers/upload.dart';
import 'package:nyoko/screens/profile/widgets/p_add_btn.dart';
import 'package:nyoko/screens/profile/widgets/p_upload_btn.dart';
import 'package:nyoko/screens/profile/widgets/portfolio_element.dart';
import 'package:nyoko/screens/profile/widgets/upload_manger_element.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:provider/provider.dart';

class UploadManagerScreen extends StatefulWidget {
  final int bookingId;
  const UploadManagerScreen({super.key, required this.bookingId});

  @override
  State<UploadManagerScreen> createState() => _UploadManagerScreenState();
}

class _UploadManagerScreenState extends State<UploadManagerScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  bool? viewOnePhoto;
  XFile? file;
  bool? blur = false;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final uploadProvider = Provider.of<FileUploadProvider>(context);

    return Scaffold(
      appBar: AppBar(
        leading: backButton(context),
      ),
      body: Container(
        padding: const EdgeInsets.only(
          top: 20,
          left: AlignmentConstants.horizontalPadding,
          right: AlignmentConstants.horizontalPadding,
        ),
        color: ColorConsts.kBackgroundColor,
        child: ContainedTabBarView(
          tabBarProperties: tabBarProperties,
          tabs: [
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.44,
              child: const Tab(
                text: 'Upload Photos',
              ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.44,
              child: const Tab(
                text: 'View Photos',
              ),
            ),
          ],
          views: [
            // Tab 1: Photos to Upload
            _buildPhotosToUploadTab(uploadProvider),

            // Tab 2: Uploaded Photos
            _buildUploadedPhotosTab(uploadProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotosToUploadTab(FileUploadProvider uploadProvider) {
    return SingleChildScrollView(
      child: Stack(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: uploadProvider.jobs.length != 0
                ? uploadProvider.jobs
                        .firstWhere(
                            (element) => element.bookingId == widget.bookingId)
                        .pendingFiles
                        .length +
                    1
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

              // Display the first list
              return UploadManagerPhotoElement(
                  url: uploadProvider.jobs
                      .firstWhere(
                          (element) => element.bookingId == widget.bookingId)
                      .pendingFiles[index - 1]
                      .path,
                  loading: true,
                  files: []);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildUploadedPhotosTab(FileUploadProvider uploadProvider) {
    return SingleChildScrollView(
      child: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.only(top: 33),
            physics: const NeverScrollableScrollPhysics(),
            itemCount: uploadProvider.jobs.length != 0
                ? uploadProvider.jobs
                        .firstWhere(
                            (element) => element.bookingId == widget.bookingId)
                        .uploadedFiles
                        .length +
                    1
                : 1,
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
                                          widget.bookingId, value)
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

              // Display the first list
              return UploadManagerPhotoElement(
                  url: uploadProvider.jobs
                      .firstWhere(
                          (element) => element.bookingId == widget.bookingId)
                      .uploadedFiles[index - 1]
                      .path,
                  loading: false,
                  file: uploadProvider.jobs
                      .firstWhere(
                          (element) => element.bookingId == widget.bookingId)
                      .uploadedFiles[index - 1],
                  files: uploadProvider.jobs
                      .firstWhere(
                          (element) => element.bookingId == widget.bookingId)
                      .uploadedFiles);
            },
          ),
        ],
      ),
    );
  }

  Widget UploadManagerPhotoElement(
      {String? url, bool? loading, List<XFile>? files, XFile? file}) {
    return Container(
      child: GestureDetector(
        onTap: () {
          if (loading == false) {
            showDialog(
                barrierColor: Colors.black.withOpacity(0.6),
                context: context,
                builder: (context) {
                  int? _currentIndex = files!
                      .indexWhere((element) => element.name == file!.name);
                  return StatefulBuilder(builder: (context, setState) {
                    return Stack(
                      children: [
                        BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                          child: AlertDialog(
                            insetPadding: const EdgeInsets.only(
                                left: 21, right: 21, bottom: 120, top: 25),
                            contentPadding: const EdgeInsets.all(0),
                            content: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned(
                                  child: Image.file(
                                    File(files![_currentIndex!].path),
                                    fit: BoxFit.fitHeight,
                                    height: 350,
                                    width: MediaQuery.of(context).size.width *
                                        0.95,
                                  ),
                                ),
                                // Positioned(
                                //   top: 10,
                                //   right: 10,
                                //   child: IconButton(
                                //     icon: Icon(
                                //       Icons.close,
                                //       color: Colors.white,
                                //     ),
                                //     onPressed: () {
                                //       setState(() {
                                //         Navigator.pop(context);
                                //       });
                                //     },
                                //   ),
                                // ),
                                Positioned(
                                  left: 0,
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.arrow_back_ios,
                                      size: 20,
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _currentIndex = ((_currentIndex! - 1) %
                                            files.length);
                                      });
                                    },
                                  ),
                                ),
                                Positioned(
                                  right: 0,
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 20,
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _currentIndex = ((_currentIndex! + 1) %
                                            files!.length);
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  });
                });
          }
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
                  decoration:
                      BoxDecoration(color: Colors.white.withOpacity(0.0)),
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
                          border:
                              Border.all(color: ColorConsts.kBodyTextColor)),
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                      ),
                    ))
                : const SizedBox()
          ],
        ),
      ),
    );
  }
}
