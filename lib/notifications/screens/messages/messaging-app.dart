import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/env_file.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/autocompletetextfieldplaces.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/functions/image_picker.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/models/prediction.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/screens/messages/Widgets/show_messages.dart';
import 'package:nyoko/notifications/screens/messages/messaging-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';

import 'package:photo_view/photo_view.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class MessagingScreenApp extends StatefulWidget {
  final int chatId;
  String? name;
  final int? id;
  String? avatar;
  Function()? onPressed;
  MessagingScreenApp(
      {super.key,
      required this.chatId,
      this.name,
      this.avatar,
      this.id,
      this.onPressed});

  @override
  State<MessagingScreenApp> createState() => _MessagingScreenAppState();
}

class _MessagingScreenAppState extends State<MessagingScreenApp> {
  bool? bottomsheets = false;
  final TextEditingController _messageController = TextEditingController();
  bool isLoading = false;
  final FocusNode _focusNode = FocusNode(
    canRequestFocus: true,
  );
  final FocusNode _locationFocusNode = FocusNode(
    canRequestFocus: true,
  );
  LatLng? myLocation = const LatLng(25.270192, 51.528550);
  final double _sizeKbs = 0;
  final int maxSizeKbs = 19 * 1024;
  final TextEditingController _searchController = TextEditingController();
  bool isMapDragged = false;
  List<XFile> image = [];
  FilePickerResult? filePicked;
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  GoogleMapController? mapController;
  MessagingController messagingController = Get.put(MessagingController());
  int currentIndex = 0;
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();

  ChatControllerGetx chatControllerGetx = ChatControllerGetx();

  @override
  void initState() {
    //if name and avatar missing, call user API
    if (widget.name == null) {
      _fetchUserData();
      EasyLoading.show(status: 'Loading...');
    }

    super.initState();
    messagingController.initMessagesPagingController();
    messagingController.messagesPagingController.value
        .addPageRequestListener((pageKey) {
      if (messagingController.currentChatId.value != 0) {
        messagingController.getPaginatedMessages(pageKey, widget.chatId);
      }
    });
    messagingController
        .connectToChat(widget.chatId)
        .then((value) => messagingController.seen(widget.chatId));
    FirebaseAnalytics.instance
        .logEvent(name: 'MessagingScreenApp', parameters: {
      'chatId': widget.chatId,
    });
  }

  Future<void> _fetchUserData() async {
    await UserData().getUserData(widget.id!).then((value) {
      setState(() {
        final data = value;
        widget.name = '${data.firstName} ${data.lastName}';
        widget.avatar = data.profilePhoto;
        EasyLoading.dismiss();
      });
    });
  }

  @override
  void dispose() {
    messagingController.disconnectFromChat();

    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    messagingController.currentChatId.value = widget.chatId;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
        onPopInvokedWithResult: (did, data) {
          messagingController.currentChatId.value = 0;
          messagingController.disconnectFromChat();
        },
        child: Obx(
          () => Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.black,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios),
                onPressed: widget.onPressed ??
                    () {
                      messagingController.disconnectFromChat();
                      Navigator.of(context).pop();
                    },
              ),
              excludeHeaderSemantics: true,
              title: GestureDetector(
                onTap: () {
                  final currentPath = GoRouter.of(context)
                      .routerDelegate
                      .currentConfiguration
                      .fullPath;
                  final updatedPath = currentPath.replaceFirst(
                      ':id', encodeBookingId(widget.id.toString()));
                  final updatedPath1 = updatedPath.replaceFirst(
                      ':chatId', encodeBookingId(widget.chatId.toString()));
                  GoRouter.of(context).go(
                      '$updatedPath1/${AppRoutes.photographerProfileScreen}/${encodeBookingId(widget.id.toString())}',
                      extra: {
                        "fromChat": true,
                        "name": widget.name,
                        "avatar": widget.avatar
                      });

                  // Navigator.of(context).push(MaterialPageRoute(
                  //     builder: (context) => PhotographerScreen(
                  //           id: widget.id!,
                  //           fromChat: false,
                  //         )));
                },
                child: Row(
                  children: [
                    widget.avatar != null && widget.avatar != ''
                        ? CircleAvatar(
                            radius: 20,
                            backgroundImage: NetworkImage(widget.avatar!),
                          )
                        : defaultUserIcon(size: 20),
                    const SizedBox(
                      width: 10,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: MediaQuery.of(context).size.width * 0.6,
                          child: Text(
                            '${widget.name}'.capitalize!,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          messagingController.connectionStatus.value,
                          style: const TextStyle(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              elevation: 10,
            ),
            body: GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
                setState(() {
                  bottomsheets = false;
                });
              },
              child: Container(
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width,
                color: ColorConsts.kBackgroundColor,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: showMessages(widget.chatId, messagingController,
                          widget.name ?? '', false, ScrollController()),
                    ),
                    Container(
                      // padding: MediaQuery.of(context).viewInsets,
                      decoration: const BoxDecoration(
                        color: ColorConsts.kCardsColor,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.1,
                            child: InkWell(
                                child:
                                    const Icon(Icons.add, color: Colors.white),
                                onTap: () => {
                                      FocusScope.of(context).unfocus(),
                                      setState(() {
                                        bottomsheets = true;
                                      })
                                      // showBottombar()
                                    }),
                          ),
                          textField(),
                          sendButton("text")
                        ],
                      ),
                    ),
                    if (bottomsheets == true) showBottombar(),
                    AlignmentConstants().bottomPaddingConst(context)
                  ],
                ),
              ),
            ),
          ),
        ));
  }

  Widget textField() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      height: 35,
      width: MediaQuery.of(context).size.width * 0.80,
      child: TextFormField(
          textCapitalization: TextCapitalization.sentences,
          controller: _messageController,
          readOnly: isLoading,
          autofocus: true,
          maxLines: 3,
          minLines: 1,
          maxLength: 1000,
          focusNode: _focusNode,
          style: const TextStyle(color: Colors.white),
          onTap: () {
            setState(() {
              bottomsheets = false;
            });
          },
          decoration: InputDecoration(
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
              borderSide: const BorderSide(
                color: ColorConsts.kInputFieldColor,
              ),
            ),
            contentPadding: const EdgeInsets.only(left: 10),
            filled: true,
            fillColor: const Color(0xff3A3B3B),
            hintText: 'Type a message',
            hintStyle: AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
            counterText: '',
          ),
          validator: Validators.messageValidation),
    );
  }

  Widget sendButton(String? type) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.1,
      child: InkWell(
        child: const Icon(Icons.send, color: Colors.white),
        onTap: () async {
          if (_messageController.text.isNotEmpty) {
            final message = Message(
                message: _messageController.text,
                seen: false,
                chatId: widget.chatId,
                seenByUser: false,
                type: "text");

            setState(() {
              _messageController.clear();
            });
            if (type == 'text') {
              await messagingController.sendMessage(message);
            }
          }
        },
      ),
    );
  }

  showBottombar() {
    // return showModalBottomSheet(
    //   context: context,
    //   shape: const RoundedRectangleBorder(
    //     borderRadius: BorderRadius.vertical(top: Radius.circular(7)),
    //   ),
    //   builder: (BuildContext context) {
    return Container(
      width: double.infinity,
      color: ColorConsts.kCardsColor,
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 25,
        runSpacing: 10,
        children: <Widget>[
          _buildBottomSheetOption(context, Icons.photo_library, 'Gallery',
              () => selectImageFromGallery,
              color: const Color(0xff7DBCFF)),
          _buildBottomSheetOption(
              context, Icons.camera_alt, 'Camera', () => selectImageFromCamera,
              color: const Color(0xffFBFEFF)),
          _buildBottomSheetOption(context, Icons.insert_drive_file, 'Document',
              () => selectFileFromDocument,
              color: const Color(0xff1FBAFF)),
          _buildBottomSheetOption(
              context, Icons.location_on, 'Location', () => selectLocation,
              color: const Color(0xff0CFFC1)),
        ],
      ),
      // );
      // },
    );
  }

  Widget _buildBottomSheetOption(
      BuildContext context, IconData icon, String label, Function() onTap,
      {Color color = Colors.white}) {
    return GestureDetector(
      onTap: onTap(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: const Color(0xff3A3B3B),
            child: Icon(icon, size: 30, color: color),
          ),
          const SizedBox(height: 5),
          Text(label, style: AppStyles.h10(color: Colors.white)),
        ],
      ),
    );
  }

  selectImageFromGallery() async {
    bool? temp = kIsWeb == true ? true : await checkForPermissions(context);
    if (temp == true) {
      pickImages(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 80,
      ).then((value) async {
        if (value != null) {
          setState(() {
            bottomsheets = false;
          });
          if (value.isNotEmpty) {
            setState(() {
              image = value;
              currentIndex = 0;
            });
            if (mounted) {
              _showImagePreview(context);
            }
          }
        }
      });
    }
  }

  selectImageFromCamera() async {
    bool? temp = kIsWeb == true ? true : await checkForPermissions(context);
    if (temp == true) {
      pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 80,
      ).then((value) async {
        setState(() {
          bottomsheets = false;
        });
        if (value != null) {
          setState(() {
            image = [value];
            currentIndex = 0;
          });
          if (mounted) {
            _showImagePreview(context);
          }
        }
      });
    }
  }

  selectFileFromDocument() async {
    bool? temp = kIsWeb == true ? true : await checkForPermissions(context);
    if (temp == true) {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
        ],
      );
      setState(() {
        bottomsheets = false;
      });

      if (result != null) {
        if (result.files.first.name.endsWith('.pdf')) {
          if (_sizeKbs > maxSizeKbs) {
            showSnackBar(
                "Unable to send file as the file size is greater than 16mb.",
                false,
                context);
          } else {
            filePicked = result;
            _showPDFPreview(context, result);
          }
        } else {
          showSnackBar("Please select a valid PDF file.", false, context);
        }
      }
    }
  }

  selectLocation() {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.only(bottom: 60),
              child: Stack(alignment: Alignment.bottomCenter, children: [
                Container(
                  height: MediaQuery.of(context).size.height * 0.94,
                  width: MediaQuery.of(context).size.width,
                  color: ColorConsts.kBackgroundColor,
                ),
                Positioned(
                  top: 20,
                  left: 10,
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    child: Row(children: [
                      Expanded(
                        flex: 1,
                        child: InkWell(
                            onTap: () {
                              Navigator.of(context).pop();

                              setState(() {
                                myLocation = const LatLng(25.270192, 51.528550);
                                _searchController.text = "";
                              });
                            },
                            child: Text(
                              "Cancel",
                              style: AppStyles.bodySemiBold(
                                  color: ColorConsts.kBodyTextColor),
                            )),
                      ),
                      const Expanded(
                        flex: 2,
                        child: Text("Send Location",
                            style: TextStyle(
                              fontFamily: kFontFamily,
                              fontSize: 18,
                              letterSpacing: -0.7,
                              color: ColorConsts.kBodyTextColor,
                              fontWeight: FontWeight.bold,
                            )),
                      )
                    ]),
                  ),
                ),
                Positioned(
                  top: 50,
                  child: Container(
                    height: 70,
                    padding:
                        const EdgeInsets.symmetric(vertical: 5, horizontal: 20),
                    width: MediaQuery.of(context).size.width,
                    child: autoCompleteTextField(_locationFocusNode),
                  ),
                ),
                Positioned(
                  top: 130,
                  child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      height: MediaQuery.of(context).size.height * 0.58,
                      width: MediaQuery.of(context).size.width,
                      color: ColorConsts.kCardsColor,
                      child: Stack(children: [
                        Container(
                          height: MediaQuery.of(context).size.height * 0.53,
                          width: MediaQuery.of(context).size.width,
                          color: ColorConsts.kBackgroundColor,
                          child: Stack(
                            children: <Widget>[
                              GoogleMap(
                                mapType: MapType.normal,
                                liteModeEnabled: false,
                                initialCameraPosition: CameraPosition(
                                  target: myLocation!,
                                  zoom: 15,
                                ),
                                mapToolbarEnabled: false,
                                myLocationEnabled: false,
                                myLocationButtonEnabled: false,
                                buildingsEnabled: false,
                                scrollGesturesEnabled: kIsWeb ? false : true,
                                zoomControlsEnabled: false,
                                zoomGesturesEnabled: true,
                                cameraTargetBounds:
                                    CameraTargetBounds.unbounded,
                                onCameraMove: (position) async {
                                  FocusManager.instance.primaryFocus?.unfocus();
                                  // Make center of the map as the picked location
                                  setState(() {
                                    myLocation =
                                        _searchController.text.isNotEmpty
                                            ? LatLng(
                                                position.target.latitude,
                                                position.target.longitude,
                                              )
                                            : myLocation;
                                  });
                                },
                                // onCameraMoveStarted: () {
                                //   isMapDragged = true;
                                // },
                                onCameraIdle: () async {
                                  FocusManager.instance.primaryFocus?.unfocus();
                                  //user dragged map
                                  if (isMapDragged!) {
                                    final GoogleMapController controller =
                                        await _controller.future;

                                    final LatLng latLng =
                                        await controller.getLatLng(
                                      ScreenCoordinate(
                                        x: (Get.size.width * 0.5).floor(),
                                        y: ((Get.size.height) * 0.70 / 2)
                                            .floor(),
                                      ),
                                    );
                                    if (!kIsWeb) {
                                      final List<Placemark> placemarks =
                                          await placemarkFromCoordinates(
                                              latLng.latitude,
                                              latLng.longitude);

                                      String address = '';
                                      if (placemarks.first.street != null &&
                                          placemarks.first.street!.isNotEmpty) {
                                        address +=
                                            '${placemarks.first.street!}, ';
                                      }

                                      if (placemarks.first.subLocality !=
                                              null &&
                                          placemarks
                                              .first.subLocality!.isNotEmpty) {
                                        address +=
                                            '${placemarks.first.subLocality!}, ';
                                      }

                                      if (placemarks.first.locality != null &&
                                          placemarks
                                              .first.locality!.isNotEmpty) {
                                        address +=
                                            '${placemarks.first.locality!}, ';
                                      }

                                      if (placemarks.first.administrativeArea !=
                                              null &&
                                          placemarks.first.administrativeArea!
                                              .isNotEmpty) {
                                        address +=
                                            '${placemarks.first.administrativeArea!}, ';
                                      }

                                      if (placemarks.first.country != null) {
                                        address += placemarks.first.country!;
                                      }
                                      // if between , two names are same, remove one
                                      List<String> addressList =
                                          address.split(', ');
                                      addressList =
                                          addressList.toSet().toList();
                                      setState(() {
                                        // ignore: unnecessary_null_comparison
                                        _searchController.text = placemarks
                                                    .first !=
                                                ""
                                            ? '${placemarks.first.street},${placemarks.first.locality},${placemarks.first.name}'
                                            : '';
                                      });
                                    }
                                    //location changed programatically
                                    else {
                                      isMapDragged = true;
                                    }
                                  }
                                },
                                onMapCreated: (GoogleMapController controller) {
                                  setState(() {
                                    mapController = controller;
                                    controller.moveCamera(
                                      CameraUpdate.newCameraPosition(
                                        CameraPosition(
                                          target: myLocation!,
                                          zoom: 15,
                                        ),
                                      ),
                                    );
                                  });
                                  _controller.complete(controller);
                                },
                              ),

                              //pick icon in center
                              Positioned(
                                top: MediaQuery.of(context).size.width * 0.5 -
                                    25,
                                left: MediaQuery.of(context).size.width * 0.5 -
                                    25,
                                child: Container(
                                  height: 50,
                                  width: 50,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(50),
                                    //little shadow
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        spreadRadius: 0.5,
                                        blurRadius: 10,
                                        offset: const Offset(0,
                                            25), // changes position of shadow
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.location_on,
                                    size: 50,
                                    color: ColorConsts.kCancelButtonColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ])

                      // Stack(
                      //   children: <Widget>[
                      //     GoogleMap(
                      //       mapType: MapType.normal,
                      //       liteModeEnabled: false,
                      //       initialCameraPosition: CameraPosition(
                      //         target: myLocation!,
                      //         zoom: 15,
                      //       ),
                      //       mapToolbarEnabled: false,
                      //       myLocationEnabled: false,
                      //       myLocationButtonEnabled: false,
                      //       buildingsEnabled: false,
                      //       scrollGesturesEnabled: true,
                      //       zoomControlsEnabled: false,
                      //       zoomGesturesEnabled: true,
                      //       cameraTargetBounds: CameraTargetBounds.unbounded,
                      //       onCameraMove: (position) async {
                      //         FocusManager.instance.primaryFocus?.unfocus();
                      //         // Make center of the map as the picked location
                      //         setState(() {
                      //           myLocation = _searchController.text.isNotEmpty
                      //               ? LatLng(
                      //                   position.target.latitude,
                      //                   position.target.longitude,
                      //                 )
                      //               : myLocation;
                      //         });
                      //       },
                      //       onCameraIdle: () async {
                      //         FocusManager.instance.primaryFocus?.unfocus();
                      //         //user dragged map
                      //         if (isMapDragged) {
                      //           final GoogleMapController controller =
                      //               await _controller.future;

                      //           myLocation = await controller.getLatLng(
                      //             ScreenCoordinate(
                      //               x: (MediaQuery.of(context).size.width * 0.5)
                      //                   .floor(),
                      //               y: ((MediaQuery.of(context).size.height) *
                      //                       0.70 /
                      //                       2)
                      //                   .floor(),
                      //             ),
                      //           );
                      //         } else {
                      //           isMapDragged = true;
                      //         }
                      //       },
                      //       onMapCreated: (GoogleMapController controller) {
                      //         setState(() {
                      //           mapController = controller;
                      //           controller.moveCamera(
                      //             CameraUpdate.newCameraPosition(
                      //               CameraPosition(
                      //                 target: myLocation!,
                      //                 zoom: 15,
                      //               ),
                      //             ),
                      //           );
                      //         });
                      //         _controller.complete(controller);
                      //       },
                      //     ),

                      //     Positioned(
                      //       top: MediaQuery.of(context).size.width * 0.5 - 25,
                      //       left: MediaQuery.of(context).size.width * 0.5 - 25,
                      //       child: Container(
                      //         height: 50,
                      //         width: 50,
                      //         decoration: BoxDecoration(
                      //           borderRadius: BorderRadius.circular(50),
                      //           //little shadow
                      //           boxShadow: [
                      //             BoxShadow(
                      //               color: Colors.black.withOpacity(0.3),
                      //               spreadRadius: 0.5,
                      //               blurRadius: 10,
                      //               offset: const Offset(
                      //                   0, 25), // changes position of shadow
                      //             ),
                      //           ],
                      //         ),
                      //         child: const Icon(
                      //           Icons.location_on,
                      //           size: 50,
                      //           color: ColorConsts.kCancelButtonColor,
                      //         ),
                      //       ),
                      //     ),
                      //   ],
                      // ),

                      ),
                ),
                Positioned(
                    bottom: 10,
                    right: 10,
                    child: sendImageButton("location", onTap: () {
                      Navigator.of(context).pop();
                    })),
                Positioned(left: 10, bottom: 10, child: personNameCard())
              ]));
        });
    // return showDialog(
    //     context: context,
    //     barrierColor: Colors.black.withOpacity(0.9),
    //     builder: (BuildContext context) {
    //       return Dialog(
    //         backgroundColor: Colors.red,
    //         insetPadding: EdgeInsets.only(
    //           bottom: 70,
    //         ),
    //         child: StatefulBuilder(builder: (context, setState) {
    //           return Container(
    //             color: ColorConsts.kBackgroundColor,
    //             padding: const EdgeInsets.symmetric(horizontal: 10),
    //             height: MediaQuery.of(context).size.height * 0.6,
    //             width: MediaQuery.of(context).size.width,
    //             child: SingleChildScrollView(
    //               child: Column(
    //                 children: [
    //                   SizedBox(
    //                     height: 20,
    //                   ),
    //                   Row(children: [
    //                     Expanded(
    //                       flex: 1,
    //                       child: InkWell(
    //                           onTap: () {
    //                             Navigator.of(context).pop();

    //                             setState(() {
    //                               myLocation =
    //                                   const LatLng(25.270192, 51.528550);
    //                               _searchController.text = "";
    //                             });
    //                           },
    //                           child: Text(
    //                             "Cancel",
    //                             style: AppStyles.bodySemiBold(
    //                                 color: ColorConsts.kBodyTextColor),
    //                           )),
    //                     ),
    //                     const Expanded(
    //                       flex: 2,
    //                       child: Text("Send Location",
    //                           style: TextStyle(
    //                             fontFamily: kFontFamily,
    //                             fontSize: 18,
    //                             letterSpacing: -0.7,
    //                             color: ColorConsts.kBodyTextColor,
    //                             fontWeight: FontWeight.bold,
    //                           )),
    //                     )
    //                   ]),
    //                   Container(
    //                     height: 70,
    //                     margin: EdgeInsets.symmetric(vertical: 5),
    //                     width: MediaQuery.of(context).size.width,
    //                     child: autoCompleteTextField(_locationFocusNode),
    //                   ),
    //                   Container(
    //                     margin: const EdgeInsets.symmetric(horizontal: 5),
    //                     height: MediaQuery.of(context).size.height * 0.58,
    //                     width: MediaQuery.of(context).size.width,
    //                     color: ColorConsts.kCardsColor,
    //                     child: Stack(
    //                       children: <Widget>[
    //                         GoogleMap(
    //                           mapType: MapType.normal,
    //                           liteModeEnabled: false,
    //                           initialCameraPosition: CameraPosition(
    //                             target: myLocation!,
    //                             zoom: 15,
    //                           ),
    //                           mapToolbarEnabled: false,
    //                           myLocationEnabled: false,
    //                           myLocationButtonEnabled: false,
    //                           buildingsEnabled: false,
    //                           scrollGesturesEnabled: true,
    //                           zoomControlsEnabled: false,
    //                           zoomGesturesEnabled: true,
    //                           cameraTargetBounds: CameraTargetBounds.unbounded,
    //                           onCameraMove: (position) async {
    //                             FocusManager.instance.primaryFocus?.unfocus();
    //                             // Make center of the map as the picked location
    //                             setState(() {
    //                               myLocation = _searchController.text.isNotEmpty
    //                                   ? LatLng(
    //                                       position.target.latitude,
    //                                       position.target.longitude,
    //                                     )
    //                                   : myLocation;
    //                             });
    //                           },
    //                           onCameraIdle: () async {
    //                             FocusManager.instance.primaryFocus?.unfocus();
    //                             //user dragged map
    //                             if (isMapDragged) {
    //                               final GoogleMapController controller =
    //                                   await _controller.future;

    //                               myLocation = await controller.getLatLng(
    //                                 ScreenCoordinate(
    //                                   x: (MediaQuery.of(context).size.width *
    //                                           0.5)
    //                                       .floor(),
    //                                   y: ((MediaQuery.of(context).size.height) *
    //                                           0.70 /
    //                                           2)
    //                                       .floor(),
    //                                 ),
    //                               );
    //                             } else {
    //                               isMapDragged = true;
    //                             }
    //                           },
    //                           onMapCreated: (GoogleMapController controller) {
    //                             setState(() {
    //                               mapController = controller;
    //                               controller.moveCamera(
    //                                 CameraUpdate.newCameraPosition(
    //                                   CameraPosition(
    //                                     target: myLocation!,
    //                                     zoom: 15,
    //                                   ),
    //                                 ),
    //                               );
    //                             });
    //                             _controller.complete(controller);
    //                           },
    //                         ),

    //                         //pick icon in center
    //                         Positioned(
    //                           top: MediaQuery.of(context).size.width * 0.5 - 25,
    //                           left:
    //                               MediaQuery.of(context).size.width * 0.5 - 25,
    //                           child: Container(
    //                             height: 50,
    //                             width: 50,
    //                             decoration: BoxDecoration(
    //                               borderRadius: BorderRadius.circular(50),
    //                               //little shadow
    //                               boxShadow: [
    //                                 BoxShadow(
    //                                   color: Colors.black.withOpacity(0.3),
    //                                   spreadRadius: 0.5,
    //                                   blurRadius: 10,
    //                                   offset: const Offset(
    //                                       0, 25), // changes position of shadow
    //                                 ),
    //                               ],
    //                             ),
    //                             child: const Icon(
    //                               Icons.location_on,
    //                               size: 50,
    //                               color: ColorConsts.kCancelButtonColor,
    //                             ),
    //                           ),
    //                         ),
    //                       ],
    //                     ),
    //                   ),
    //                   SizedBox(
    //                     height: 20,
    //                   ),
    //
    //                   //     //map
    //                 ],
    //               ),
    //             ),
    //           );
    //         }),
    //       );
    //     });
  }

  autoCompleteTextField(FocusNode focus) => GooglePlaceAutoCompleteTextField(
        textEditingController: _searchController,
        googleAPIKey: envConsts().GOOGLE_MAP_API_KEY, showError: false,

        inputDecoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
          fillColor: ColorConsts.kInputFieldColor,
          filled: true,
          focusedBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
            borderSide: const BorderSide(
              color: ColorConsts.kInputFieldColor,
            ),
          ),
          hintText: _searchController.text == ""
              ? 'Search Location'
              : _searchController.text,
          hintStyle: AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor),
          prefixIcon: const Icon(
            Icons.search,
            color: ColorConsts.kHeadingsAndLogosColor,
          ),
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
            borderSide: const BorderSide(
              color: ColorConsts.kInputFieldColor,
            ),
          ),
        ),
        boxDecoration: const BoxDecoration(border: null),
        debounceTime: 500, // default 600 ms,
        isLatLngRequired: true, // if you required coordinates from place detail
        getPlaceDetailWithLatLng: (Prediction prediction) async {
          isMapDragged = false;
          myLocation = LatLng(
              double.parse(prediction.lat!), double.parse(prediction.lng!));
          mapController?.animateCamera(CameraUpdate.newCameraPosition(
              CameraPosition(
                  target: LatLng(double.parse(prediction.lat!),
                      double.parse(prediction.lng!)),
                  zoom: 17)));

          focus.unfocus();

          setState(() {
            _searchController.text = prediction.description!;
          });
        }, // this callback is called when isLatLngRzequired is true

        //if user searched the location then it would take that location, if he drags it, it would detect location from the map.
        itemClick: (Prediction prediction) {
          isMapDragged = false;
          _searchController.text = prediction.description!;
          focus.unfocus();
          _searchController.selection = TextSelection.fromPosition(
              TextPosition(offset: prediction.description!.length));
        },
        // if we want to make custom list item builder
        itemBuilder: (context, index, Prediction prediction) {
          return Container(
              decoration: BoxDecoration(
                color: ColorConsts.kCardsColor.withOpacity(0.8),
              ),
              padding: const EdgeInsets.all(0),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.all(0),
                leading: const Icon(
                  Icons.location_on_outlined,
                  color: ColorConsts.kCancelButtonColor,
                ),
                title: Text(
                  prediction.description!,
                  style: const TextStyle(
                    color: ColorConsts.kBodyTextColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    fontFamily: kFontFamily,
                    letterSpacing: 1,
                  ),
                ),
              ));
        },
        // want to show close icon
        isCrossBtnShown: false,
      );

  void _showPDFPreview(BuildContext context, FilePickerResult imageFile) {
    Timer(const Duration(seconds: 1), () {});
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.only(bottom: 69),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: MediaQuery.of(context).size.height * 0.9,
                width: MediaQuery.of(context).size.width,
                color: ColorConsts.kBackgroundColor,
              ),
              Container(
                padding: const EdgeInsets.only(bottom: 60),
                child: kIsWeb
                    ? SfPdfViewer.memory(
                        imageFile.files.first.bytes!,
                        key: _pdfViewerKey,
                      )
                    : SfPdfViewer.file(
                        File(filePicked!.paths.first!),
                        key: _pdfViewerKey,
                      ),
              ),
              Positioned(
                  top: 10,
                  left: 10,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      setState(() {
                        bottomsheets = false;
                      });
                    },
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width * 0.1,
                      child: const CircleAvatar(
                        backgroundColor: Color(0xff3A3B3B),
                        child: ClipOval(
                          child: Icon(Icons.close,
                              color: ColorConsts.kHeadingsAndLogosColor),
                        ),
                      ),
                    ),
                  )),
              Positioned(
                  bottom: 20,
                  right: 20,
                  child: sendImageButton("doc", onTap: () {
                    Navigator.of(context).pop();
                  })),
              Positioned(left: 20, bottom: 20, child: personNameCard())
            ],
          ),
        );
      },
    );
  }

  void _showImagePreview(
    BuildContext context,
  ) {
    const maxKb = 19 * 1024;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.only(bottom: 69),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    color: Colors.black.withOpacity(0.8),
                    padding: const EdgeInsets.only(
                        bottom: 120), // Adjust for preview at the bottom
                    child: image.isNotEmpty
                        ? PageView.builder(
                            itemCount: image.length,
                            onPageChanged: (index) {
                              setState(() {
                                currentIndex = index;
                              });
                            },
                            itemBuilder: (context, index) {
                              return kIsWeb
                                  ? Container(
                                      height: 250,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Image.network(
                                        image[currentIndex].path,
                                        fit: BoxFit.fitWidth,
                                      ),
                                    )
                                  : PhotoView(
                                      imageProvider: FileImage(
                                          File(image[currentIndex].path)),
                                      minScale:
                                          PhotoViewComputedScale.contained *
                                              0.9,
                                      maxScale:
                                          PhotoViewComputedScale.covered * 2,
                                      enableRotation: true,
                                    );
                            },
                          )
                        : const Center(
                            child: Text(
                              'No images to display',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: InkWell(
                      onTap: () {
                        //clear all images when user closes the dialog
                        image.clear();
                        Navigator.of(context).pop();
                      },
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.1,
                        child: const CircleAvatar(
                          backgroundColor: Color(0xff3A3B3B),
                          child: ClipOval(
                            child: Icon(Icons.close,
                                color: ColorConsts.kHeadingsAndLogosColor),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // //size of image
                  if (image.isNotEmpty && !kIsWeb)
                    Positioned(
                      top: 20,
                      right: 20,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: maxKb >
                                  File(image[currentIndex].path).lengthSync() ~/
                                      1024
                              ? Colors.black.withOpacity(0.5)
                              : Colors.red.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          File(image[currentIndex].path).lengthSync() ~/ 1024 >
                                  1024
                              ? "${(File(image[currentIndex].path).lengthSync() ~/ 1024 / 1024).toStringAsFixed(2)}mb"
                              : "${File(image[currentIndex].path).lengthSync() ~/ 1024}kb",
                          style:
                              AppStyles.h10(color: ColorConsts.kBodyTextColor),
                        ),
                      ),
                    ),

                  Positioned(
                      bottom: 20,
                      right: 20,
                      child: sendImageButton("image", onTap: () {
                        Navigator.of(context).pop();
                      })),
                  Positioned(left: 20, bottom: 20, child: personNameCard()),
                  Positioned(
                    bottom: 60, // Adjust this for preview height
                    left: 20,
                    right: 0,
                    child: SizedBox(
                      height: 50,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: image.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                currentIndex = index;
                              });
                            },
                            child: Stack(
                              children: [
                                Container(
                                  width: 50,
                                  margin: const EdgeInsets.only(right: 5),
                                  height: 45,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                        AlignmentConstants.borderRadius),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                        AlignmentConstants.borderRadius),
                                    child: kIsWeb
                                        ? Image.network(
                                            image[index].path,
                                            fit: BoxFit.cover,
                                          )
                                        : Image.file(
                                            File(image[index].path),
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                ),
                                if (currentIndex == index)
                                  Positioned(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          image.removeAt(index);
                                          if (image.isEmpty) {
                                            Navigator.of(context).pop();
                                          } else {
                                            currentIndex = image.length - 1;
                                          }
                                        });
                                      },
                                      child: Container(
                                        width: 50,
                                        margin: const EdgeInsets.only(right: 5),
                                        height: 45,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                              AlignmentConstants.borderRadius),
                                          border: Border.all(
                                            color: ColorConsts.kBodyTextColor,
                                            width: 1,
                                          ),
                                          color: Colors.black.withOpacity(0.5),
                                        ),
                                        child: const Icon(
                                          Icons.delete_outline,
                                          color: ColorConsts.kBodyTextColor,
                                          size: 35,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget personNameCard() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        color: ColorConsts.kCardsColor,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6.0),
      child: Row(
        mainAxisSize: MainAxisSize
            .min, // Ensures the Row only takes up the required space
        children: [
          widget.avatar != null && widget.avatar != ''
              ? CircleAvatar(
                  radius: 10,
                  backgroundImage: NetworkImage(widget.avatar!),
                )
              : defaultUserIcon(size: 10),
          const SizedBox(
              width: 8.0), // Adds some space between the avatar and the name
          Text(widget.name!,
              style: AppStyles.h10(color: ColorConsts.kBodyTextColor)),
        ],
      ),
    );
  }

  Widget sendImageButton(String type, {Function? onTap}) {
    return InkWell(
      onTap: () async {
        EasyLoading.show(status: "Sending");
        if (type == 'image') {
          await messagingController.sendImage(image, widget.chatId, context);
        } else if (type == "doc") {
          await messagingController.sendFile(
              filePicked!, widget.chatId, context);
        } else if (type == "location") {
          final message = Message(
            message: "${myLocation!.latitude},${myLocation!.longitude}",
            seen: false,
            type: "location",
            chatId: widget.chatId,
            seenByUser: false,
          );
          print(message.message);
          await messagingController.sendLocation(message);
          EasyLoading.dismiss();
          setState(() {
            bottomsheets = false;
            myLocation = const LatLng(25.270192, 51.528550);
            _searchController.text = "";
          });
        }
        onTap!();
      },
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.1,
        child: const CircleAvatar(
          backgroundColor: ColorConsts.kBodyTextColor,
          child: ClipOval(
            child: Icon(Icons.send, color: ColorConsts.blackColor),
          ),
        ),
      ),
    );
  }
}

final messageImageTypes = [
  'chat_file_png',
  'chat_file_jpg',
];

final messageDocTypes = [
  'chat_file_pdf',
];

final messageTypeBookings = [
  "booking",
  "revision_accepted",
  "booking_revision_request",
  "revision_request",
  "revision_rejected"
];
