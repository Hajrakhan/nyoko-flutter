import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/screens/settings/profile/widgets/inpurfeild.dart';
import 'package:http/http.dart' as http;
import 'package:nyoko/screens/settings/widgets/settingTile.dart';

class AttachLinkStatefulWidget extends StatefulWidget {
  final BuildContext context;
  final String bookingId;
  final String bookingStatus;
  final bool isWeb;
  final BuildContext screenContext;

  const AttachLinkStatefulWidget({
    required this.context,
    required this.bookingId,
    required this.bookingStatus,
    required this.isWeb,
    required this.screenContext,
    Key? key,
  }) : super(key: key);

  @override
  State<AttachLinkStatefulWidget> createState() =>
      _AttachLinkStatefulWidgetState();
}

class _AttachLinkStatefulWidgetState extends State<AttachLinkStatefulWidget> {
  GoogleSignInAccount? _currentUser;
  String? accessToken;
  List<Map<String, dynamic>> _driveFolders = [];
  BookingDetailController bookingDetailController = Get.find();

  GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/drive.file',
      'https://www.googleapis.com/auth/drive',
    ],
  );

  String? _manualLink;
  String? _linkError;
  bool _attaching = false;

  // New state variables for popup
  bool _showFolderPopup = false;
  Map<String, dynamic>? _selectedFolder;
  bool _loadingFolders = false;

  @override
  void initState() {
    super.initState();

    _googleSignIn.onCurrentUserChanged.listen((account) async {
      final auth = await account?.authentication;
      bookingDetailController.selectedFolder = _selectedFolder;

      setState(() {
        _currentUser = account;

        if (auth != null) {
          accessToken = auth.accessToken;
          print('Access Token: $accessToken');
          // Save it for future use in API calls
        }
      });
    });

    _googleSignIn.signInSilently();
  }

  Future<void> _handleSignIn() async {
    try {
      final account = await _googleSignIn.signIn();
      final auth = await account?.authentication;

      setState(() {
        _currentUser = account;
      });

      if (auth != null) {
        accessToken = auth.accessToken;
        print('Access Token: $accessToken');
        // Save it for future use in API calls
      }

      print(Uri.base.origin + '/__/auth/handler');
    } catch (error) {
      setState(() {
        _linkError = "Google sign-in failed: $error";
      });
    }
  }

  Future<void> _handleSignOut() => _googleSignIn.disconnect();

  Future<void> _handleManualAttach() async {
    if (_manualLink == null || _manualLink!.trim().isEmpty) {
      setState(() => _linkError = "Please enter a link.");
      return;
    }
    if (!Uri.tryParse(_manualLink!)!.isAbsolute ?? true) {
      setState(
          () => _linkError = "Please enter a valid link (e.g. https://...)");
      return;
    }
    setState(() => _attaching = true);
    // Call your backend to attach the link
    // await Bookings().attachALink(widget.bookingId, _manualLink!.trim());
    setState(() => _attaching = false);
    Navigator.of(context).pop();
    // Show success message
  }

  Future<void> _pickDriveFolder() async {
    setState(() {
      _loadingFolders = true;
      _showFolderPopup = true;
      _selectedFolder = null;
    });

    try {
      // Query only folders
      final response = await http.get(
        Uri.parse(
            'https://www.googleapis.com/drive/v3/files?q=mimeType%3D%27application%2Fvnd.google-apps.folder%27&fields=files(id%2Cname)'),
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List folders = data['files'];
        setState(() {
          _driveFolders = List<Map<String, dynamic>>.from(folders);
          _loadingFolders = false;
        });
        if (folders.isEmpty) {
          showSnackBar("No folders found.", false, context);
          setState(() {
            _showFolderPopup = false;
          });
        }
      } else {
        print('Failed to fetch folders: ${response.statusCode}');
        print(response.body);
        setState(() {
          _loadingFolders = false;
        });
        showSnackBar("Failed to fetch folders", false, context);
      }
    } catch (e) {
      print('Error fetching folders: $e');
      setState(() {
        _loadingFolders = false;
      });
      showSnackBar("Error fetching folders: $e", false, context);
    }
  }

  void _selectFolder() async {
    if (_selectedFolder != null) {
      // Handle folder selection - you can modify this to attach the folder link
      final folderId = _selectedFolder!['id'];
      final folderName = _selectedFolder!['name'];
      final folderLink = 'https://drive.google.com/drive/folders/$folderId';

      // Set the folder link in the text field
      bookingDetailController.linkController.value.text = folderLink;
      int status = await Bookings().attachALink(int.parse(widget.bookingId),
          bookingDetailController.linkController.value.text);
      if (status == 200) {
        shareFolderWithUser(
            folderId: folderId,
            emailAddress: "nyoko.app@gmail.com",
            accessToken: accessToken!);
        bookingDetailController.selectedFolder = _selectedFolder;
        showSnackBar("Selected folder: $folderName", true, context);

        setState(() {
          _showFolderPopup = false;
          _selectedFolder = null;
        });
      } else {
        showSnackBar(
            "An error occurred while adding the folder. Please check your link and try again.",
            false,
            context);
      }
    }
  }

  Future<void> shareFolderWithUser({
    required String folderId,
    required String emailAddress,
    required String accessToken,
  }) async {
    final url =
        'https://www.googleapis.com/drive/v3/files/$folderId/permissions';

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'role': 'writer', // Change to 'reader' if view-only access is needed
        'type': 'user',
        'emailAddress': emailAddress,
      }),
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      print('Failed to share folder: $error');
      // Replace with your toast/snackbar handler
    } else {
      print('Folder successfully shared with $emailAddress');
      // e.g., Fluttertoast.showToast(msg: "Folder shared with $emailAddress");
    }
  }

  void _cancelFolderSelection() {
    setState(() {
      _showFolderPopup = false;
      _selectedFolder = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Form(
          key: bookingDetailController.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: EdgeInsets.only(bottom: 5),
                child: Text(
                  'Attach a link',
                  style: WebStyles.h6Bold(
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                ),
              ),
              Text(
                "You can either attach a link manually or login with Google Drive to link a folder.",
                style: WebStyles.h9(
                  ColorConsts.kBodyTextColor,
                  letterspacing: 0.5,
                ),
              ),
              const SizedBox(height: 15),
              inputField(
                context: context,
                isWeb: true,
                title: 'Paste Google Drive or any link here',
                controller: bookingDetailController.linkController.value,
                inputType: TextInputType.text,
                obscureText: false,
                maxLines: 1,
                validator: Validators.attachALinkValidation,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: buttonCustom(
                      context: context,
                      title: _attaching ? "Attaching..." : "Attach",
                      onPressed: () async {
                        _handleManualAttach();
                      },
                    ),
                  )
                ],
              ),
              divider(),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.center,
              //   children: [
              //     _currentUser == null
              //         ? BookingDetailWidgets.actionButton(
              //             icon: Icon(Icons.login),
              //             title: "Login with Google Drive",
              //             onPressed: _handleSignIn,
              //             color: Colors.grey)
              //         : Column(
              //             children: [
              //               Text("Logged in as: ${_currentUser!.email}"),
              //               const SizedBox(
              //                 height: 20,
              //               ),
              //               BookingDetailWidgets.actionButton(
              //                 icon: Icon(Icons.upload),
              //                 title: "Pick Google Drive Folder",
              //                 onPressed: _pickDriveFolder,
              //                 color: Colors.blue,
              //               ),
              //               if (bookingDetailController.selectedFolder != null)
              //                 Padding(
              //                     padding: EdgeInsets.only(top: 10),
              //                     child: Text(
              //                       "Selected Folder: ${bookingDetailController.selectedFolder!['name']}",
              //                       style: TextStyle(color: Colors.blue),
              //                     )),
              //               const SizedBox(
              //                 height: 10,
              //               ),
              //               TextButton(
              //                 onPressed: _handleSignOut,
              //                 child: Text("Logout"),
              //               ),
              //             ],
              //           ),
              //   ],
              // ),
              SizedBox(height: 40),
            ],
          ),
        ),

        // Folder Selection Popup
        if (_showFolderPopup)
          Container(
            color: Colors.black,
            child: Center(
              child: Container(
                margin: EdgeInsets.all(20),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: ColorConsts.popupColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Select Google Drive Folder',
                          style: WebStyles.h6Bold(
                            color: ColorConsts.kHeadingsAndLogosColor,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: _cancelFolderSelection,
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    if (_loadingFolders)
                      Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 10),
                          Text('Loading folders...'),
                        ],
                      )
                    else if (_driveFolders.isEmpty)
                      Text('No folders found in your Google Drive')
                    else
                      Container(
                        constraints: BoxConstraints(
                          maxHeight: 200,
                          minHeight: 100,
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: ColorConsts.kBodyTextColor),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<Map<String, dynamic>>(
                                  isExpanded: true,
                                  dropdownColor: Colors.black,
                                  hint: Text(
                                    'Select a folder',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 12),
                                  ),
                                  value: _selectedFolder,
                                  items: _driveFolders.map((folder) {
                                    return DropdownMenuItem<
                                        Map<String, dynamic>>(
                                      value: folder,
                                      child: Row(
                                        children: [
                                          Icon(Icons.folder,
                                              color: Colors.blue),
                                          SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              folder['name'],
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (Map<String, dynamic>? value) {
                                    setState(() {
                                      _selectedFolder = value;
                                    });
                                  },
                                ),
                              ),
                            ),
                            SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(right: 8),
                                    child: buttonCustom(
                                      context: context,
                                      title: "Cancel",
                                      onPressed: _cancelFolderSelection,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(left: 8),
                                    child: buttonCustom(
                                      context: context,
                                      title: "Select",
                                      onPressed: _selectedFolder != null
                                          ? _selectFolder
                                          : null,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
