import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/screens/drive-file=screen.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'dart:convert';

import 'package:url_launcher/url_launcher.dart';

class AlbumCard extends StatefulWidget {
  final String? url;
  final bool loading;
  final int bookingId;
  final String bookingStatus;

  const AlbumCard({
    super.key,
    this.url,
    required this.loading,
    required this.bookingId,
    required this.bookingStatus,
  });

  @override
  State<AlbumCard> createState() => _AlbumCardState();
}

class _AlbumCardState extends State<AlbumCard> {
  bool open = false;
  bool googleLoggedIn = false;
  bool imagesLoading = false;
  bool copying = false;
  bool copySuccess = false;
  String? copyError;
  BookingDetailController bookingDetailController = Get.find();

  List<Map<String, dynamic>> driveFiles = [];
  GoogleSignInAccount? _user;
  GoogleSignInAuthentication? _auth;

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/drive',
      'https://www.googleapis.com/auth/drive.readonly',
    ],
  );

  @override
  void initState() {
    super.initState();
    _googleSignIn.onCurrentUserChanged.listen((account) async {
      final auth = await account?.authentication;
      setState(() {
        _user = account;

        if (auth != null) {
          _auth = auth;
          googleLoggedIn = true;
        }
      });
      if (widget.url != null) _autoFetch();
    });

    _googleSignIn.signInSilently();
  }

  Future<void> _autoFetch() async {
    if (_auth != null && driveFiles.isEmpty) {
      await fetchDriveFilesAndMakePublic(widget.url!, _auth!.accessToken!);
    }
  }

  Future<void> signIn() async {
    final account = await _googleSignIn.signIn();
    final auth = await account?.authentication;

    if (auth != null) {
      setState(() {
        _user = account;
        _auth = auth;
        googleLoggedIn = true;
      });
    }
  }

  Future<void> fetchDriveFilesAndMakePublic(
      String url, String accessToken) async {
    final folderId = extractFolderId(url);
    if (folderId == null) return;

    setState(() => imagesLoading = true);

    final response = await http.get(
      Uri.parse(
          "https://www.googleapis.com/drive/v3/files?q='${folderId}' in parents&fields=files(id,name,thumbnailLink,webViewLink)"),
      headers: {
        'Authorization': 'Bearer $accessToken',
      },
    );

    if (response.statusCode == 401) {
      setState(() {
        googleLoggedIn = false;
        open = false;
      });
      return;
    }

    final data = jsonDecode(response.body);
    final List files = data['files'];
    setState(() {
      driveFiles = List<Map<String, dynamic>>.from(files);
      imagesLoading = false;
    });
    // Make each file public
    for (var file in files) {
      await http.post(
        Uri.parse(
            'https://www.googleapis.com/drive/v3/files/${file['id']}/permissions'),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'role': 'reader', 'type': 'anyone'}),
      );
    }

    setState(() {
      driveFiles = List<Map<String, dynamic>>.from(files);
      imagesLoading = false;
    });
  }

  Future<void> handleCopyToDrive() async {
    if (_auth == null) return;
    setState(() {
      copying = true;
      copyError = null;
    });

    try {
      final folderId =
          await createFolder("Nyoko Photoshoot", _auth!.accessToken!);
      for (var file in driveFiles) {
        await copyFileToUserDrive(file['id'], _auth!.accessToken!, folderId);
      }

      final newFolderUrl = "https://drive.google.com/drive/folders/$folderId";

      // TODO: Call your backend to attach link with booking
      print("Attach $newFolderUrl to booking ${widget.bookingId}");
      int status = await Bookings().attachALink(widget.bookingId, newFolderUrl);
      if (status == 200) {
        showSnackBar(
          "Photos copied to your drive",
          true,
          context,
        );
      } else {
        showSnackBar(
          "Failed to copy photos to your drive, Try again later",
          false,
          context,
        );
      }

      setState(() {
        copySuccess = true;
      });
    } catch (e) {
      setState(() {
        copyError = "Copy failed: $e";
      });
    } finally {
      setState(() {
        copying = false;
      });
    }
  }

  Future<String> createFolder(String name, String accessToken) async {
    final response = await http.post(
      Uri.parse('https://www.googleapis.com/drive/v3/files'),
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'mimeType': 'application/vnd.google-apps.folder',
        'parents': ['root'],
      }),
    );

    final data = jsonDecode(response.body);
    return data['id'];
  }

  Future<void> copyFileToUserDrive(
      String fileId, String accessToken, String folderId) async {
    final response = await http.post(
      Uri.parse('https://www.googleapis.com/drive/v3/files/$fileId/copy'),
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'parents': [folderId],
        'copied': true
      }),
    );
    print(response.body);
  }

  @override
  Widget build(BuildContext context) {
    if (!googleLoggedIn) {
      return BookingDetailWidgets.actionButton(
          icon: Icon(
            Icons.login,
          ),
          title: "Login with Google Drive",
          onPressed: signIn,
          color: Colors.grey);
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
                child: BookingDetailWidgets.actionButton(
                    fill: false,
                    icon: const Icon(Icons.image,
                        color: ColorConsts.kHighlightColor, size: 16),
                    title: "View Photos",
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => DriveFilesScreen(
                                driveFiles: driveFiles,
                              )));
                    },
                    color: ColorConsts.kHighlightColor)),
            const SizedBox(width: 10),
            Expanded(
                child: BookingDetailWidgets.actionButton(
                    fill: false,
                    icon: const Icon(Icons.share,
                        color: ColorConsts.kExtraColor, size: 16),
                    title: "Share Link",
                    onPressed: () {
                      showDialog(
                          context: context,
                          builder: (context1) => AlertDialog(
                                backgroundColor: Colors.black,
                                title: Text("Share Link"),
                                content: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: ColorConsts.kCardsColor,
                                        width: 0.5),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.5,
                                        height: 80,
                                        child: Text(
                                          "https://beta.qpcdoha.com/${AppRoutes.viewImageScreen}/${bookingDetailController.bookingId}",
                                          maxLines: 4,
                                        ),
                                      ),
                                      IconButton(
                                          onPressed: () {
                                            Clipboard.setData(ClipboardData(
                                                text: widget.url!));
                                            showSnackBar(
                                                SuccessMessage
                                                    .copiedToClipboard,
                                                true,
                                                context);
                                            Navigator.of(context1).pop();
                                          },
                                          icon: Icon(Icons.copy,
                                              color: Colors.white))
                                    ],
                                  ),
                                ),
                              ));
                    },
                    color: ColorConsts.kExtraColor)),
          ],
        ),
        const SizedBox(width: 10),
        if (widget.bookingStatus == "Delivered")
          BookingDetailWidgets.actionButton(
              fill: false,
              color: Colors.green,
              onPressed: copying ? () {} : handleCopyToDrive,
              icon: const Icon(Icons.copy, size: 15),
              title: copying
                  ? "Saving..."
                  : copySuccess
                      ? "Saved!"
                      : "Copy to Drive"),
        if (_user != null)
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text("Logged in as: ${_user!.email}"),
              ),
              InkWell(
                onTap: () async {
                  signIn();
                },
                child: Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text("Switch account",
                      style: TextStyle(
                        color: ColorConsts.kHighlightColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline,
                        decorationColor: ColorConsts.kHighlightColor,
                      )),
                ),
              )
            ],
          ),
        if (copyError != null)
          Text(copyError!, style: const TextStyle(color: Colors.red)),
      ],
    );
  }
}

String? extractFolderId(String url) {
  final regex = RegExp(r'/folders/([a-zA-Z0-9-_]+)');
  final match = regex.firstMatch(url);
  return match?.group(1);
}
