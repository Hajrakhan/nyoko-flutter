import 'dart:io';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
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
      child: Column(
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
            padding: EdgeInsets.only(top: 33),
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
                    .pendingFiles[index - 1]
                    .path,
                loading: true,
                onTap: () {},
              );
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
                  onTap: () {});
            },
          ),
        ],
      ),
    );
  }

  Widget viewPhoto() {
    return Container(
      width: 100,
      height: 100,
      color: Colors.amber,
    );
  }
}
