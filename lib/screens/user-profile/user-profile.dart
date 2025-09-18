import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/screens/external-linkk-screen.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/not-used-screen/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:nyoko/models/my-shoots.dart';
import 'package:nyoko/models/my-submissions.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'package:nyoko/screens/user-profile/settings-drawer.dart';
import 'package:nyoko/screens/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/screens/settings/profile/controller/user-profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

import 'package:nyoko/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/random.dart' as js;

// Mock album model
class Album {
  final int id;
  final String title;
  final String date;
  final String image;
  final String photographer;

  Album(
      {required this.id,
      required this.title,
      required this.date,
      required this.image,
      required this.photographer});
}

final mockAlbums = [
  Album(
      id: 1,
      title: "Wedding Shoot",
      date: "May 2025",
      image: "assets/album1.jpg",
      photographer: "Ali Studios"),
  Album(
      id: 2,
      title: "Birthday Bash",
      date: "March 2025",
      image: "assets/album2.jpg",
      photographer: "Fatima Clicks"),
  Album(
      id: 3,
      title: "Casual Portraits",
      date: "January 2025",
      image: "assets/album3.jpg",
      photographer: "LensCraft"),
];

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  ProfileController profileController = ProfileController();
  UserProfileController userProfileController =
      Get.put(UserProfileController());

  @override
  void initState() {
    // TODO: implement initState
    profileController.getProfile();
    userProfileController.getMapUploads();
    userProfileController.getMyShoots();
    userProfileController.getSharedWithMe();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
        length: 1,
        child: Scaffold(
          appBar: AppBar(
            title: SizedBox(
              width: 80,
              child: Image.asset(
                AppIcons.appLogo,
                fit: BoxFit.contain,
              ),
            ),
            centerTitle: false,
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              Padding(
                  padding: EdgeInsets.only(right: 20),
                  child: Builder(
                    builder: (context) => IconButton(
                      onPressed: () {
                        Scaffold.of(context).openEndDrawer();
                      },
                      icon: Icon(
                        Icons.menu,
                        color: ColorConsts.kBodyTextColor,
                      ),
                    ),
                  ))
            ],
          ),
          endDrawer: buildDrawer(context),
          backgroundColor: Colors.black,
          body: Padding(
            padding: const EdgeInsets.only(top: 20, left: 12, right: 12),
            child: Column(
              children: [
                Obx(() => profileController.isProfileLoadin.value == false
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                              onTap: () {
                                GoRouter.of(context).go(
                                    '/${AppRoutes.userProfileRoute}/${AppRoutes.sendinviteScreen}');
                              },
                              child: CircleAvatar(
                                radius: 40,
                                backgroundImage: profileController
                                            .profile.value.profileImage !=
                                        null
                                    ? NetworkImage(profileController
                                        .profile.value.profileImage!)
                                    : null,
                                backgroundColor: Colors.grey[800],
                                child: (profileController
                                                .profile.value.profileImage ==
                                            null ||
                                        profileController
                                                .profile.value.profileImage ==
                                            "")
                                    ? const Icon(Icons.person,
                                        color: Colors.white)
                                    : null, // optional for placeholder background
                              )),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${profileController.profile.value.firstName ?? ""} ${profileController.profile.value.lastName ?? ""}"
                                      .capitalize!,
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                                if (profileController.profile.value.about != "")
                                  Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 2),
                                      child: Text(
                                        profileController.profile.value.about ??
                                            "",
                                        maxLines: 1,
                                        style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 11),
                                      )),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () {
                                    profileController.initializeController();
                                    GoRouter.of(context).go(
                                        "/${AppRoutes.userProfileRoute}/${AppRoutes.profileScreen}/${encodeBookingId("1")}");
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(7),
                                      border: Border.all(
                                          color: ColorConsts.kBodyTextColor
                                              .withOpacity(0.6),
                                          width: 1),
                                    ),
                                    child: const Text(
                                      "Edit Profile",
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ],
                      )
                    : SizedBox()),
                const SizedBox(height: 30),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TabBar(
                    indicatorColor: Colors.white,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white54,
                    tabs: [
                      Tab(
                        icon: SvgPicture.asset(
                          AppIcons.mapUploadsIcon,
                          height: 24,
                          width: 22,
                        ),
                      ),
                      //       Tab(
                      //         icon: SvgPicture.asset(AppIcons.myShootsIcon,
                      //             height: 22, width: 22),
                      //       ),
                      //       Tab(
                      //         icon: SvgPicture.asset(
                      //           AppIcons.shareWithMeIcon,
                      //           height: 22,
                      //           width: 22,
                      //         ),
                      //       ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Obx(() => Expanded(
                      child: TabBarView(
                        children: [
                          AlbumGrid(
                              submissionList: userProfileController
                                      .mapUploads.value.results ??
                                  []),
                          //           // AlbumGrid1(
                          //           //     albums: userProfileController
                          //           //             .myShoots.value.results ??
                          //           //         []),
                          //           // AlbumGrid1(
                          //           //     albums: userProfileController
                          //           //             .sharedWithMe.value.results ??
                          //           //         []),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ));
  }
}

class AlbumGrid1 extends StatefulWidget {
  final List<MyShoots> albums;
  AlbumGrid1({super.key, required this.albums});

  @override
  State<AlbumGrid1> createState() => _AlbumGrid1State();
}

class _AlbumGrid1State extends State<AlbumGrid1> {
  Map<String, dynamic>? _selectedFolder;
  String? _linkError;
  bool _showFolderPopup = false;
  bool _loadingFolders = false;

  Rx<TextEditingController> linkController = TextEditingController().obs;

  String? accessToken;
  GoogleSignInAccount? _currentUser;
  RxBool googleLoggedIn = false.obs;

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/drive.file',
      'https://www.googleapis.com/auth/drive',
    ],
  );
  List<Map<String, dynamic>> _driveFolders = [];

  @override
  void initState() {
    // TODO: implement initState
    _googleSignIn.onCurrentUserChanged.listen((account) async {
      final auth = await account?.authentication;

      setState(() {
        _currentUser = account;
        if (auth != null) {
          accessToken = auth.accessToken;
          print('Access Token: $accessToken');
          googleLoggedIn = true.obs;
          // Save it for future use in API calls
        }
      });
    });

    _googleSignIn.signInSilently();

    super.initState();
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
        googleLoggedIn = true.obs;
        // Save it for future use in API calls
      }

      print(Uri.base.origin + '/__/auth/handler');
    } catch (error) {
      setState(() {
        _linkError = "Google sign-in failed: $error";
      });
    }
  }

  void _cancelFolderSelection() {
    setState(() {
      _showFolderPopup = false;
      _selectedFolder = null;
    });
  }

  Future<void> _pickDriveFolder() async {
    print("DEBUG: _pickDriveFolder called");
    setState(() {
      _loadingFolders = true;
      _showFolderPopup = true;
      _selectedFolder = null;
    });
    print("DEBUG: _showFolderPopup set to: $_showFolderPopup");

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
        _openPopup();
        print(
            "DEBUG: Found ${folders.length} folders, _showFolderPopup: $_showFolderPopup");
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
      int status = await Bookings().attachADriveLink(folderLink);
      if (status == 200) {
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

  Future<void> _handleSignOut() => _googleSignIn.disconnect();

  // Method to manually show the popup for testing
  void _showPopupForTesting() {
    setState(() {
      _showFolderPopup = true;
      _loadingFolders = false;
      // Add some mock folders for testing
      _driveFolders = [
        {'id': '1', 'name': 'Test Folder 1'},
        {'id': '2', 'name': 'Test Folder 2'},
        {'id': '3', 'name': 'My Photos Folder'},
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    print("DEBUG: build() called, _showFolderPopup: $_showFolderPopup");
    if (widget.albums.isEmpty) {
      return _buildUploadButton(
        context,
        () {
          if (googleLoggedIn.value == true) {
            _pickDriveFolder();
          } else {
            _handleSignIn();
          }
        },
        googleLoggedIn.value == true
            ? "Attach google drive Folder by clicking here"
            : "Login with google to attach folder",
        widget: googleLoggedIn.value == true
            ? Text(
                "Logged in as: ${_currentUser?.email ?? 'Unknown'}",
                style: TextStyle(color: Colors.green, fontSize: 12),
              )
            : SizedBox(),
      );
      // return const Center(child: Text("No albums found"));
    }
    return Stack(
      children: [
        Column(children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: ListView.builder(
                itemCount: widget.albums.length + 1,
                itemBuilder: (context, item) {
                  // Add test button at the end of the list
                  if (item == widget.albums.length) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: ElevatedButton(
                        onPressed: () {
                          if (googleLoggedIn.value == true) {
                            _pickDriveFolder();
                          } else {
                            _handleSignIn();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConsts.kHighlightColor,
                          padding: EdgeInsets.symmetric(
                              vertical: 12, horizontal: 24),
                        ),
                        child: Text(
                          googleLoggedIn.value == true
                              ? "Show Drive Folder Popup"
                              : "Login with Google First",
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                    );
                  }

                  // Regular album items
                  int? bookingId;
                  DateTime? bookingDate;
                  if (widget.albums[item].booking != null) {
                    bookingId = widget.albums[item].booking!.id!;
                    bookingDate = widget.albums[item].bookingDate!;
                  } else if (widget.albums[item].deliverable != null) {
                    bookingId = widget.albums[item].deliverable!.id!;
                    bookingDate = widget.albums[item].dateCreated!;
                  }

                  return InkWell(
                      onTap: () {
                        // GoRouter.of(context).go(
                        //     '/${AppRoutes.userProfileRoute}/${AppRoutes.viewImageScreen}/${bookingId!}');
                        if (kIsWeb) {
                          try {
                            js.WebFunctions()
                                .open(widget.albums[item].externalLink!);
                          } catch (e) {
                            showSnackBar(
                                ValidationErrors.invalidUrl, false, context);
                          }
                        } else {
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (context) => ExternalLinkScreen(
                                  widget.albums[item].externalLink!)));
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 20),
                        margin: EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: ColorConsts.kCardsColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: ColorConsts.kCardsColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.file_copy_rounded,
                                  color: ColorConsts.kBodyTextColor),
                            ),
                            SizedBox(width: 10),
                            Text(
                                "${bookingDate!.day} ${monthNameShort(bookingDate.month)} ${bookingDate.year}")
                          ],
                        ),
                      ));
                }),
          ),
        ]),
      ],
    );
  }

  void _openPopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: ColorConsts.popupColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text("Select Google Drive Folder"),
          content: _loadingFolders
              ? Center(child: CircularProgressIndicator())
              : Container(
                  color: Colors.red
                      .withOpacity(0.8), // Changed to red for debugging
                  child: Center(
                    child: Container(
                      margin: EdgeInsets.all(20),
                      padding: EdgeInsets.all(20),
                      constraints: BoxConstraints(
                        maxWidth: 400,
                        maxHeight: MediaQuery.of(context).size.height * 0.7,
                      ),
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
                                icon: Icon(Icons.close, color: Colors.white),
                                onPressed: _cancelFolderSelection,
                              ),
                            ],
                          ),
                          SizedBox(height: 20),
                          if (_loadingFolders)
                            Column(
                              children: [
                                CircularProgressIndicator(
                                  color: ColorConsts.kHighlightColor,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Loading folders...',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            )
                          else if (_driveFolders.isEmpty)
                            Text(
                              'No folders found in your Google Drive',
                              style: TextStyle(color: Colors.white),
                            )
                          else
                            Flexible(
                              child: Column(
                                children: [
                                  Container(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 12),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: ColorConsts.kBodyTextColor),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child:
                                          DropdownButton<Map<String, dynamic>>(
                                        isExpanded: true,
                                        dropdownColor: ColorConsts.kCardsColor,
                                        hint: Text(
                                          'Select a folder',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14),
                                        ),
                                        value: _selectedFolder,
                                        items: _driveFolders.map((folder) {
                                          return DropdownMenuItem<
                                              Map<String, dynamic>>(
                                            value: folder,
                                            child: Row(
                                              children: [
                                                Icon(Icons.folder,
                                                    color: ColorConsts
                                                        .kHighlightColor),
                                                SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    folder['name'],
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                        color: Colors.white),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                        onChanged:
                                            (Map<String, dynamic>? value) {
                                          setState(() {
                                            _selectedFolder = value;
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 20),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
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
          actions: [
            TextButton(
              onPressed: _cancelFolderSelection,
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: _selectFolder,
              child: Text("Select"),
            ),
          ],
        );
      },
    );
  }
}

class AlbumGrid3 extends StatelessWidget {
  final List<Album> albums;
  const AlbumGrid3({super.key, required this.albums});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.only(top: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1, // Can make responsive
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.3,
      ),
      itemCount: albums.length,
      itemBuilder: (context, index) {
        final album = albums[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 3)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.asset(album.image,
                    fit: BoxFit.cover, height: 120, width: double.infinity),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(album.title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                    const SizedBox(height: 2),
                    Text("by ${album.photographer}",
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white54)),
                    const SizedBox(height: 2),
                    Text(album.date,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white54)),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () {},
                      child: const Text("View Album",
                          style: TextStyle(
                              fontSize: 12, color: Colors.blueAccent)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AlbumGrid extends StatelessWidget {
  final List<MySubmissionList> submissionList;
  const AlbumGrid({super.key, required this.submissionList});

  @override
  Widget build(BuildContext context) {
    if (submissionList.isEmpty) {
      return _buildUploadButton(
        context,
        () {
          GoRouter.of(context).go('/${AppRoutes.addPhotoScreen}');
        },
        "Supported formats: JPG, PNG, WebP",
      );
    }

    return MasonryGridView.builder(
      shrinkWrap: true,
      gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Number of columns
      ),
      itemCount: submissionList.length + 1,
      mainAxisSpacing: 10, // Vertical spacing
      crossAxisSpacing: 10, // Horizontal spacing
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildUploadButton(
            context,
            () {
              GoRouter.of(context).go('/${AppRoutes.addPhotoScreen}');
            },
            "Supported formats: JPG, PNG, WebP",
          );
        }
        final album = submissionList[index - 1];

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => PhotographerPortfolioImageView(
                      currentIndex: index,
                      images: submissionList
                          .map((e) => PortfolioImage(file: e.file.file))
                          .toList(),
                    )));
          },
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: album.file!.file == null
                ? Icon(Icons.broken_image)
                : CachedNetworkImage(
                    imageUrl: album.file.file,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorWidget: (context, error, stackTrace) {
                      return const Icon(Icons.broken_image);
                    },
                  ),
          ),
        );
      },
    );
  }
}

Widget _buildUploadButton(context, Function()? onTap, String t2,
    {Widget widget = const SizedBox()}) {
  return GestureDetector(
    onTap: () => onTap!(),
    child: Container(
      width: double.infinity,
      height: 150,
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: ColorConsts.kBodyTextColor),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(
              Icons.add,
              color: ColorConsts.kBodyTextColor,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            t2,
            style: AppStyles.h10(color: Colors.white, letterSpacing: 0.0),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          widget
        ],
      ),
    ),
  );
}
