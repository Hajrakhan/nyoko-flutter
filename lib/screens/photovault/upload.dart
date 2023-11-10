import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/providers/upload.dart';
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

    return DefaultTabController(
      length: 2, // Two tabs: Photos to Upload and Uploaded Photos
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Upload Manager'),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Photos to Upload'),
              Tab(text: 'Uploaded Photos'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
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
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          //button to add a file to upload
          //if uploading is in progress then disable the button
          if (uploadProvider.jobs
              .any((element) => element.bookingId == widget.bookingId))
            if (uploadProvider.jobs
                .firstWhere((element) => element.bookingId == widget.bookingId)
                .uploading)
              Container(
                padding: const EdgeInsets.all(10),
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  border: Border.all(color: ColorConsts.kCardsColor),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const TextButton(
                  onPressed: null,
                  child: Text('Add File to Upload',
                      style: TextStyle(
                        color: ColorConsts.kCardsColor,
                        fontWeight: FontWeight.bold,
                      )),
                ),
              ),
          //else enable the button
          if (uploadProvider.jobs
              .any((element) => element.bookingId == widget.bookingId))
            if (!uploadProvider.jobs
                .firstWhere((element) => element.bookingId == widget.bookingId)
                .uploading)
              Container(
                padding: const EdgeInsets.all(10),
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  border: Border.all(color: ColorConsts.kHeadingsAndLogosColor),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: TextButton(
                  onPressed: () {
                    EasyLoading.show(status: 'Adding Files to Upload');

                    ImagePicker()
                        .pickMultiImage(imageQuality: 50)
                        .then((value) => {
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
                                  uploadProvider.createJob(widget.bookingId),
                                  //add the files to the job
                                  uploadProvider.addFilesToJob(
                                      widget.bookingId, value)
                                },
                            });
                    EasyLoading.dismiss();
                  },
                  child: const Text('Add File to Upload',
                      style: TextStyle(
                        color: ColorConsts.kHeadingsAndLogosColor,
                        fontWeight: FontWeight.bold,
                      )),
                ),
              ),
          //if there is no job with the booking id then show a button to create a new job
          if (!uploadProvider.jobs
              .any((element) => element.bookingId == widget.bookingId))
            Container(
              padding: const EdgeInsets.all(10),
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                border: Border.all(color: ColorConsts.kHeadingsAndLogosColor),
                borderRadius: BorderRadius.circular(6),
              ),
              child: TextButton(
                onPressed: () {
                  EasyLoading.show(status: 'Adding Files to Upload');

                  ImagePicker()
                      .pickMultiImage(imageQuality: 50)
                      .then((value) => {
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
                                uploadProvider.createJob(widget.bookingId),
                                //add the files to the job
                                uploadProvider.addFilesToJob(
                                    widget.bookingId, value)
                              }
                          });
                  EasyLoading.dismiss();
                },
                child: const Text('Add File to Upload',
                    style: TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontWeight: FontWeight.bold,
                    )),
              ),
            ),

          // hide if no job with the booking id
          if (uploadProvider.jobs
                  .any((element) => element.bookingId == widget.bookingId) &&
              uploadProvider.jobs
                  .firstWhere(
                      (element) => element.bookingId == widget.bookingId)
                  .pendingFiles
                  .isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.only(bottom: 20, top: 20),
                  child: const Text(
                    'Files to Upload',
                    style: TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),

          //list of files to upload if there is a job with the booking id
          if (uploadProvider.jobs
              .any((element) => element.bookingId == widget.bookingId))
            Expanded(
              child: ListView.builder(
                  itemCount: uploadProvider.jobs
                      .firstWhere(
                          (element) => element.bookingId == widget.bookingId)
                      .pendingFiles
                      .length,
                  itemBuilder: (context, index) {
                    return Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(color: ColorConsts.kCardsColor),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child:
                          //list Tile with image text and status
                          ListTile(
                        leading: Image.file(
                          File(uploadProvider.jobs
                              .firstWhere((element) =>
                                  element.bookingId == widget.bookingId)
                              .pendingFiles[index]
                              .path),
                          height: 50,
                          width: 50,
                          fit: BoxFit.cover,
                        ),
                        trailing: IconButton(
                          onPressed: () {
                            //remove the file from the job
                            uploadProvider.removeFileFromJob(
                                widget.bookingId,
                                uploadProvider.jobs
                                    .firstWhere((element) =>
                                        element.bookingId == widget.bookingId)
                                    .pendingFiles[index]);
                          },
                          icon: const Icon(
                            Icons.delete,
                            color: ColorConsts.kHeadingsAndLogosColor,
                          ),
                        ),
                        title: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              //get the file name
                              uploadProvider.jobs
                                  .firstWhere((element) =>
                                      element.bookingId == widget.bookingId)
                                  .pendingFiles[index]
                                  .path
                                  .split('/')
                                  .last,
                              style: const TextStyle(
                                color: ColorConsts.kHeadingsAndLogosColor,
                                fontWeight: FontWeight.normal,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                            ),
                            const SizedBox(
                              height: 5,
                            ),

                            //progress bar
                            LinearProgressIndicator(
                              value: //if file is in uploaded files list then progress is 1 else 0
                                  uploadProvider.jobs
                                          .firstWhere((element) =>
                                              element.bookingId ==
                                              widget.bookingId)
                                          .uploadedFiles
                                          .any((element) =>
                                              element.path ==
                                              uploadProvider.jobs
                                                  .firstWhere((element) =>
                                                      element.bookingId ==
                                                      widget.bookingId)
                                                  .pendingFiles[index]
                                                  .path)
                                      ? 0
                                      : 1,
                              backgroundColor:
                                  ColorConsts.kHeadingsAndLogosColor,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                  ColorConsts.kCardsColor),
                            ),
                          ],
                        ),
                        subtitle: const Text(
                          'Pending',
                          style: TextStyle(
                            color: ColorConsts.kHeadingsAndLogosColor,
                            fontWeight: FontWeight.normal,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  }),
            ),
          //no files to upload
          if (!(uploadProvider.jobs
                  .any((element) => element.bookingId == widget.bookingId)) ||
              uploadProvider.jobs
                  .firstWhere(
                      (element) => element.bookingId == widget.bookingId)
                  .pendingFiles
                  .isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              margin: const EdgeInsets.only(bottom: 180),
              // decoration: BoxDecoration(
              //   border: Border.all(color:ColorConsts.kCardsColor),
              //   borderRadius: BorderRadius.circular(6),
              // ),
              child: const Center(
                child: Text(
                  'No Files to Upload Yet',
                  style: TextStyle(
                    color: ColorConsts.kHeadingsAndLogosColor,
                    fontWeight: FontWeight.normal,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              //else enable the button
              if (uploadProvider.jobs.any(
                      (element) => element.bookingId == widget.bookingId) &&
                  uploadProvider.jobs
                      .firstWhere(
                          (element) => element.bookingId == widget.bookingId)
                      .pendingFiles
                      .isNotEmpty)
                if (!uploadProvider.jobs
                    .firstWhere(
                        (element) => element.bookingId == widget.bookingId)
                    .uploading)
                  TextButton(
                    onPressed: () async {
                      var res =
                          await uploadProvider.uploadFiles(widget.bookingId);
                      if (uploadProvider.jobs
                          .firstWhere((element) =>
                              element.bookingId == widget.bookingId)
                          .pendingFiles
                          .isEmpty) {
                        // _tabController!.animateTo(1);
                      }
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: ColorConsts.kCardsColor,
                      padding: const EdgeInsets.all(6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: const Text('Start Uploading',
                        style: TextStyle(
                          color: ColorConsts.kHeadingsAndLogosColor,
                          fontWeight: FontWeight.bold,
                        )),
                  ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUploadedPhotosTab(FileUploadProvider uploadProvider) {
    return Container(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          if (uploadProvider.jobs
                  .any((element) => element.bookingId == widget.bookingId) &&
              uploadProvider.jobs
                  .firstWhere(
                      (element) => element.bookingId == widget.bookingId)
                  .uploadedFiles
                  .isNotEmpty)
            Expanded(
              child: ListView.builder(
                  itemCount: uploadProvider.jobs
                      .firstWhere(
                          (element) => element.bookingId == widget.bookingId)
                      .uploadedFiles
                      .length,
                  itemBuilder: (context, index) {
                    return Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(color: ColorConsts.kCardsColor),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child:
                          //list Tile with image text and status
                          ListTile(
                        leading: Image.file(
                          File(uploadProvider.jobs
                              .firstWhere((element) =>
                                  element.bookingId == widget.bookingId)
                              .uploadedFiles[index]
                              .path),
                          height: 50,
                          width: 50,
                          fit: BoxFit.cover,
                        ),
                        title: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              //get the file name
                              uploadProvider.jobs
                                  .firstWhere((element) =>
                                      element.bookingId == widget.bookingId)
                                  .uploadedFiles[index]
                                  .path
                                  .split('/')
                                  .last,
                              style: const TextStyle(
                                color: ColorConsts.kHeadingsAndLogosColor,
                                fontWeight: FontWeight.normal,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                            ),
                            const SizedBox(
                              height: 5,
                            ),

                            //progress bar
                            const LinearProgressIndicator(
                              value: 1,
                              backgroundColor:
                                  ColorConsts.kHeadingsAndLogosColor,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  ColorConsts.kCardsColor),
                            ),
                          ],
                        ),
                        subtitle: const Text('Uploaded',
                            style: TextStyle(
                              color: ColorConsts.kCardsColor,
                              fontWeight: FontWeight.normal,
                              fontSize: 14,
                            )),
                      ),
                    );
                  }),
            ),
          if (uploadProvider.jobs
                  .any((element) => element.bookingId == widget.bookingId) &&
              uploadProvider.jobs
                  .firstWhere(
                      (element) => element.bookingId == widget.bookingId)
                  .uploadedFiles
                  .isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: ColorConsts.kCardsColor),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Center(
                child: Text(
                  'No Files Uploaded Yet',
                  style: TextStyle(
                    color: ColorConsts.kHeadingsAndLogosColor,
                    fontWeight: FontWeight.normal,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
        ]));
  }
}
