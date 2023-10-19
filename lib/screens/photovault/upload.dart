import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/upload.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class UploadManagerScreen1 extends StatefulWidget {
  //requires a booking id
  final int bookingId;
  UploadManagerScreen1({super.key, required this.bookingId});

  @override
  State<UploadManagerScreen1> createState() => _UploadManagerScreenState();
}

class _UploadManagerScreenState extends State<UploadManagerScreen1> {
  @override
  Widget build(BuildContext context) {
    //provider
    final uploadProvider = Provider.of<FileUploadProvider>(context);
    return Scaffold(
        appBar: AppBar(
          title: const Text('Upload Manager'),
        ),
        body: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //button to add a file to upload
                //if uploading is in progress then disable the button
                if (uploadProvider.jobs
                    .any((element) => element.bookingId == widget.bookingId))
                  if (uploadProvider.jobs
                      .firstWhere(
                          (element) => element.bookingId == widget.bookingId)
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
                      .firstWhere(
                          (element) => element.bookingId == widget.bookingId)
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
                                        uploadProvider
                                            .createJob(widget.bookingId),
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
                                      uploadProvider
                                          .createJob(widget.bookingId),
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
                //Spacer
                const SizedBox(
                  height: 20,
                ),
                //currently uploading file
                //if there is a job with the booking id and there is a file being uploaded
                if (uploadProvider.jobs.any(
                        (element) => element.bookingId == widget.bookingId) &&
                    //see the file being uploaded in uloadingFile
                    uploadProvider.jobs
                            .firstWhere((element) =>
                                element.bookingId == widget.bookingId)
                            .uloadingFile !=
                        null)
                  Shimmer.fromColors(
                    baseColor: Colors.black38,
                    highlightColor: Colors.black12,
                    child: Container(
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
                              .uloadingFile!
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
                                  .uloadingFile!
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
                            const LinearProgressIndicator(
                              value: 1,
                              backgroundColor: kSecondaryColor,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(kPrimaryColor),
                            ),
                          ],
                        ),
                        subtitle: const Text(
                          'Uploading',
                          style: TextStyle(
                            color: kSecondaryColor,
                            fontWeight: FontWeight.normal,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    //if there is a job with the booking id then show the number of files uploaded
                    if (uploadProvider.jobs.any(
                        (element) => element.bookingId == widget.bookingId))
                      const Text(
                        'Files Uploaded',
                        style: TextStyle(
                          color: kSecondaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    const SizedBox(
                      width: 10,
                    ),
                    //start uploading button
                    //if uploading is in progress then disable the button
                    if (uploadProvider.jobs.any(
                        (element) => element.bookingId == widget.bookingId))
                      if (uploadProvider.jobs
                          .firstWhere((element) =>
                              element.bookingId == widget.bookingId)
                          .uploading)
                        TextButton(
                          onPressed: null,
                          style: TextButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            padding: const EdgeInsets.all(6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text('Uploading...',
                              style: TextStyle(
                                color: kSecondaryColor,
                                fontWeight: FontWeight.bold,
                              )),
                        ),
                    //else enable the button
                    if (uploadProvider.jobs.any(
                        (element) => element.bookingId == widget.bookingId))
                      if (!uploadProvider.jobs
                          .firstWhere((element) =>
                              element.bookingId == widget.bookingId)
                          .uploading)
                        TextButton(
                          onPressed: () {
                            //start uploading
                            uploadProvider.uploadFiles(widget.bookingId);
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
                const SizedBox(
                  height: 20,
                ),
                //list of files uploaded if there is a job with the booking id and there are files uploaded
                if (uploadProvider.jobs.any(
                        (element) => element.bookingId == widget.bookingId) &&
                    uploadProvider.jobs
                        .firstWhere(
                            (element) => element.bookingId == widget.bookingId)
                        .uploadedFiles
                        .isNotEmpty)
                  Expanded(
                    child: ListView.builder(
                        itemCount: uploadProvider.jobs
                            .firstWhere((element) =>
                                element.bookingId == widget.bookingId)
                            .uploadedFiles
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
                                            element.bookingId ==
                                            widget.bookingId)
                                        .uploadedFiles[index]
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
                                    value: 1,
                                    backgroundColor: kSecondaryColor,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        kPrimaryColor),
                                  ),
                                ],
                              ),
                              subtitle: Text('Uploaded',
                                  style: TextStyle(
                                    color: kAccentColor,
                                    fontWeight: FontWeight.normal,
                                    fontSize: 14,
                                  )),
                            ),
                          );
                        }),
                  ),
                //else show no files uploaded
                if (uploadProvider.jobs.any(
                        (element) => element.bookingId == widget.bookingId) &&
                    uploadProvider.jobs
                        .firstWhere(
                            (element) => element.bookingId == widget.bookingId)
                        .uploadedFiles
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
                        'No Files Uploaded Yet',
                        style: TextStyle(
                          color: kSecondaryColor,
                          fontWeight: FontWeight.normal,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(
                  height: 20,
                ),
                // hide if no job with the booking id
                if (uploadProvider.jobs
                    .any((element) => element.bookingId == widget.bookingId))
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
                            .firstWhere((element) =>
                                element.bookingId == widget.bookingId)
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
                                              element.bookingId ==
                                              widget.bookingId)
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
                                            element.bookingId ==
                                            widget.bookingId)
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
                                        const AlwaysStoppedAnimation<Color>(
                                            kPrimaryColor),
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

                //if there is no job with the booking id then show center text with border and button to add files to upload
                if (!uploadProvider.jobs
                    .any((element) => element.bookingId == widget.bookingId))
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
              ],
            )));
  }
}
