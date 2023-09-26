import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/upload.dart';
import 'package:provider/provider.dart';

class UploadManagerScreen extends StatefulWidget {
  //requires a booking id
  final int bookingId;
  UploadManagerScreen({super.key, required this.bookingId});

  @override
  State<UploadManagerScreen> createState() => _UploadManagerScreenState();
}

class _UploadManagerScreenState extends State<UploadManagerScreen> {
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
              children: [
                //button to add a file to upload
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
                //Spacer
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
                              border: Border.all(color: kSecondaryColor),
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
                              title: Text(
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
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                              ),
                              subtitle: Text('Pending'),
                            ),
                          );
                        }),
                  ),
              ],
            )));
  }
}
