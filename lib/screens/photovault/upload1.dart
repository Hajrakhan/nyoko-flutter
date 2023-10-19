import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/upload.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class UploadManagerScreen extends StatefulWidget {
  final int bookingId;
  UploadManagerScreen({super.key, required this.bookingId});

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
            tabs: [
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
                  border: Border.all(color: kAccentColor),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const TextButton(
                  onPressed: null,
                  child: Text('Add File to Upload',
                      style: TextStyle(
                        color: kAccentColor,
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
                  border: Border.all(color: kSecondaryColor),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: TextButton(
                  onPressed: () {
                    ImagePicker()
                        .pickMultiImage(imageQuality: 50)
                        .then((value) => {
                              //check if there is a job with the booking id
                              if (uploadProvider.jobs.any((element) =>
                                  element.bookingId == widget.bookingId))
                                {
                                  //add the files to the job
                                  uploadProvider.addFilesToJob(
                                      widget.bookingId, value!)
                                }
                              else
                                {
                                  //create a new job
                                  uploadProvider.createJob(widget.bookingId),
                                  //add the files to the job
                                  uploadProvider.addFilesToJob(
                                      widget.bookingId, value!)
                                }
                            });
                  },
                  child: const Text('Add File to Upload',
                      style: TextStyle(
                        color: kSecondaryColor,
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
                border: Border.all(color: kSecondaryColor),
                borderRadius: BorderRadius.circular(6),
              ),
              child: TextButton(
                onPressed: () {
                  ImagePicker()
                      .pickMultiImage(imageQuality: 50)
                      .then((value) => {
                            //check if there is a job with the booking id
                            if (uploadProvider.jobs.any((element) =>
                                element.bookingId == widget.bookingId))
                              {
                                //add the files to the job
                                uploadProvider.addFilesToJob(
                                    widget.bookingId, value!)
                              }
                            else
                              {
                                //create a new job
                                uploadProvider.createJob(widget.bookingId),
                                //add the files to the job
                                uploadProvider.addFilesToJob(
                                    widget.bookingId, value!)
                              }
                          });
                },
                child: const Text('Add File to Upload',
                    style: TextStyle(
                      color: kSecondaryColor,
                      fontWeight: FontWeight.bold,
                    )),
              ),
            ),
          const SizedBox(
            height: 20,
          ),
          // hide if no job with the booking id
          if (uploadProvider.jobs
                  .any((element) => element.bookingId == widget.bookingId) &&
              uploadProvider.jobs
                  .firstWhere(
                      (element) => element.bookingId == widget.bookingId)
                  .pendingFiles
                  .isNotEmpty)
            const Text(
              'Files to Upload',
              style: TextStyle(
                color: kSecondaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          const SizedBox(
            height: 20,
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
                        border: Border.all(color: kAccentColor),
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
                            color: kSecondaryColor,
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
                                color: kSecondaryColor,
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
                              backgroundColor: kSecondaryColor,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(kPrimaryColor),
                            ),
                          ],
                        ),
                        subtitle: const Text(
                          'Pending',
                          style: TextStyle(
                            color: kSecondaryColor,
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
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: kAccentColor),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Center(
                child: Text(
                  'No Files to Upload Yet',
                  style: TextStyle(
                    color: kSecondaryColor,
                    fontWeight: FontWeight.normal,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          Row(
            children: [
              //start uploading button
              //if uploading is in progress then disable the button
              // if (uploadProvider.jobs
              //     .any((element) => element.bookingId == widget.bookingId))
              //   if (uploadProvider.jobs
              //       .firstWhere(
              //           (element) => element.bookingId == widget.bookingId)
              //       .uploading)

              // TextButton(
              //   onPressed: null,
              //   style: TextButton.styleFrom(
              //     backgroundColor: kPrimaryColor,
              //     padding: const EdgeInsets.all(6),
              //     shape: RoundedRectangleBorder(
              //       borderRadius: BorderRadius.circular(6),
              //     ),
              //   ),
              //   child: const Text('Uploading...',
              //       style: TextStyle(
              //         color: kSecondaryColor,
              //         fontWeight: FontWeight.bold,
              //       )),
              // ),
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
                      EasyLoading.show(status: 'Uploading...');
                      var res =
                          await uploadProvider.uploadFiles(widget.bookingId);
                      if (res == true) {
                        EasyLoading.dismiss();
                      }
                      _tabController!.animateTo(1);
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: kAccentColor,
                      padding: const EdgeInsets.all(6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: const Text('Start Uploading',
                        style: TextStyle(
                          color: kSecondaryColor,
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
    // Your UI for the "Uploaded Photos" tab goes here
    // You can reuse your existing code, but customize it for this tab.
    // Make sure to use the 'uploadProvider' to retrieve and display the data.
    // You can list the uploaded photos in this tab.

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
          // Your UI for the "Uploaded Photos" tab
          // ...
          ),
    );
  }
}
