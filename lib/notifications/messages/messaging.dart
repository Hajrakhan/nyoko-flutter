import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/booking-detail/screens/map-view-screen.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/messages/messaging-controller.dart';
import 'package:nyoko/notifications/widgets/booking_tile.dart';
import 'package:nyoko/notifications/widgets/image_tile.dart';
import 'package:nyoko/notifications/widgets/map_tile.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/notifications/widgets/message.dart';
import 'package:nyoko/search/photogrpaher_profile.dart/photographer.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class MessagingScreen extends StatefulWidget {
  final int chatId;
  String? name;
  final int? id;
  String? avatar;
  Function()? onPressed;
  MessagingScreen(
      {super.key,
      required this.chatId,
      this.name,
      this.avatar,
      this.id,
      this.onPressed});

  @override
  State<MessagingScreen> createState() => _MessagingScreenState();
}

class _MessagingScreenState extends State<MessagingScreen> {
  bool? bottomsheets = false;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();
  bool isLoading = false;
  final FocusNode _focusNode = FocusNode(
    canRequestFocus: true,
  );
  LatLng? myLocation = const LatLng(25.270192, 51.528550);

  final TextEditingController _searchController = TextEditingController();
  bool isMapDragged = false;
  List<XFile> image = [];
  FilePickerResult? filePicked;
  Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  GoogleMapController? mapController;
  MessagingController messagingController = Get.put(MessagingController());
  int currentIndex = 0;

  ChatControllerGetx chatControllerGetx = ChatControllerGetx();

  @override
  void initState() {
    //if name and avatar missing, call user API
    if (widget.name == null) {
      _fetchUserData();
      EasyLoading.show(status: 'Loading...');
    }

    super.initState();
    messagingController
        .connectToChat(widget.chatId)
        .then((value) => messagingController.seen(widget.chatId));
    FirebaseAnalytics.instance.logEvent(name: 'MessagingScreen', parameters: {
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
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          messagingController.disconnectFromChat();
          return true;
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
                  PersistentNavBarNavigator.pushNewScreen(context,
                      withNavBar: true,
                      screen: PhotographerProfile(
                        id: widget.id!,
                        fromChat: true,
                      ));
                },
                child: Row(
                  children: [
                    widget.avatar != null && widget.avatar != ''
                        ? CircleAvatar(
                            radius: 20,
                            backgroundImage: NetworkImage(widget.avatar!),
                          )
                        : const Icon(
                            Icons.person,
                            size: 40,
                          ),
                    const SizedBox(
                      width: 10,
                    ),
                    Text(
                      '${widget.name}'.capitalize!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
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
                        child: messagingController.chatIsLoading.value == true
                            ? ListView.builder(
                                itemCount: 10,
                                itemBuilder: (context, index) {
                                  return Shimmer.fromColors(
                                    baseColor: Colors.grey[300]!,
                                    highlightColor:
                                        const Color.fromRGBO(245, 245, 245, 1)!,
                                    child: Container(
                                      padding: const EdgeInsets.only(
                                          top: 8, left: 8, right: 8),
                                      margin: const EdgeInsets.only(bottom: 10),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(40),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 8,
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  width: double.infinity,
                                                  height: 8,
                                                  color: Colors.white,
                                                ),
                                                const SizedBox(
                                                  height: 8,
                                                ),
                                                Container(
                                                  width: double.infinity,
                                                  height: 8,
                                                  color: Colors.white,
                                                ),
                                                const SizedBox(
                                                  height: 8,
                                                ),
                                                Container(
                                                  width: 40,
                                                  height: 8,
                                                  color: Colors.white,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              )
                            : ListView.builder(
                                controller: _scrollController,
                                itemCount: messagingController.messages.length,
                                reverse: true,
                                itemBuilder: (context, index) {
                                  if (messagingController
                                          .messages[index].type ==
                                      "text") {
                                    return MessageTile(
                                        isRead: messagingController
                                                .messages[index].seen ??
                                            false,
                                        time: timeAgo(messagingController
                                            .messages[index].created),
                                        profileImageUrl:
                                            '${messagingController.messages[index].userId!.profilePhoto}',
                                        message: messagingController
                                                .messages[index].message ??
                                            '',
                                        isMe: ProfileController().isMe(null,
                                            username: messagingController
                                                .messages[index]
                                                .userId
                                                ?.username));
                                  } else if (messageTypeBookings.contains(
                                      messagingController
                                          .messages[index].type)) {
                                    return BookingTile(
                                        price: ProfileController()
                                                .isVerifiedPhotographer
                                            ? messagingController
                                                .messages[index]
                                                .bookingModel!
                                                .photographerCurrencyPrice!
                                                .toString()
                                            : messagingController
                                                .messages[index]
                                                .bookingModel!
                                                .userCurrencyPrice!
                                                .toString(),
                                        index: index,
                                        messageId: messagingController
                                            .messages[index].id,
                                        type: messagingController
                                            .messages[index].type!,
                                        name: widget.name,
                                        chatId: messagingController
                                            .messages[index].chatId!,
                                        isMe: ProfileController().isMe(null,
                                            username: messagingController
                                                .messages[index]
                                                .userId
                                                ?.username),
                                        booking: messagingController
                                            .messages[index].bookingModel,
                                        bookingId: int.parse(messagingController
                                            .messages[index].message!));
                                  } else if (messageImageTypes.contains(
                                      messagingController
                                          .messages[index].type)) {
                                    return ImageTile(
                                        index: index,
                                        messageId: messagingController
                                            .messages[index].id,
                                        type: "Photo",
                                        name: widget.name,
                                        chatId: messagingController
                                            .messages[index].chatId!,
                                        isMe: ProfileController().isMe(null,
                                            username: messagingController
                                                .messages[index]
                                                .userId
                                                ?.username));
                                  } else if (messageDocTypes.contains(
                                      messagingController
                                          .messages[index].type)) {
                                    print(messagingController
                                        .messages[index].fileMessage!.file);
                                    return ImageTile(
                                        index: index,
                                        messageId: messagingController
                                            .messages[index].id,
                                        type: "File",
                                        name: widget.name,
                                        chatId: messagingController
                                            .messages[index].chatId!,
                                        isMe: ProfileController().isMe(null,
                                            username: messagingController
                                                .messages[index]
                                                .userId
                                                ?.username));
                                  } else {
                                    return MapTile(
                                        cameraPosition: CameraPosition(
                                          target: messagingController
                                              .messages[index].latlng!,
                                          zoom: 15,
                                        ),
                                        latLng: messagingController
                                            .messages[index!].latlng!,
                                        index: index,
                                        isMe: ProfileController().isMe(null,
                                            username: messagingController
                                                .messages[index]
                                                .userId
                                                ?.username));
                                  }
                                })),
                    Container(
                      padding: MediaQuery.of(context).viewInsets,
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
                    if (bottomsheets == true) showBottombar()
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
          decoration: InputDecoration(
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
              borderSide: const BorderSide(
                color: ColorConsts.kInputFieldColor,
              ),
            ),
            contentPadding: const EdgeInsets.only(left: 10),
            filled: true,
            fillColor: Color(0xff3A3B3B),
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
            );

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
          Text(label, style: AppStyles.captionBold(color: Colors.white)),
        ],
      ),
    );
  }

  selectImageFromGallery() async {
    bool? temp = await checkForPermissions(context);
    if (temp == true) {
      ImagePicker()
          .pickMultiImage(requestFullMetadata: false, imageQuality: 100)
          .then((value) async {
        setState(() {
          bottomsheets = false;
        });
        if (value.isNotEmpty) {
          setState(() {
            image = value;
            currentIndex = 0;
          });

          _showImagePreview(context);
        }
      });
    }
  }

  selectImageFromCamera() async {
    bool? temp = await checkForPermissions(context);
    if (temp == true) {
      ImagePicker()
          .pickImage(source: ImageSource.camera, requestFullMetadata: false)
          .then((value) async {
        setState(() {
          bottomsheets = false;
        });
        if (value != null) {
          setState(() {
            image = [value];
            currentIndex = 0;
          });
          _showImagePreview(context);
        }
      });
    }
  }

  selectFileFromDocument() async {
    bool? temp = await checkForPermissions(context);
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
        filePicked = result;
        _showPDFPreview(context, result);
      }
    }
  }

  selectLocation() {
    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.only(bottom: 70),
              child: Stack(
                children: [
                  Container(
                    height: MediaQuery.of(context).size.height * 0.9,
                    width: MediaQuery.of(context).size.width,
                    color: ColorConsts.kBackgroundColor,
                  ),
                  Positioned(
                      top: 10,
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
                                    myLocation =
                                        const LatLng(25.270192, 51.528550);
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
                      )),

                  Positioned(
                    bottom: 70,
                    child: Container(
                      margin: const EdgeInsets.only(left: 10, right: 20),
                      height: MediaQuery.of(context).size.height * 0.58,
                      width: MediaQuery.of(context).size.width * 0.95,
                      color: ColorConsts.kCardsColor,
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
                            scrollGesturesEnabled: true,
                            zoomControlsEnabled: false,
                            zoomGesturesEnabled: true,
                            cameraTargetBounds: CameraTargetBounds.unbounded,
                            onCameraMove: (position) async {
                              FocusManager.instance.primaryFocus?.unfocus();
                              // Make center of the map as the picked location
                              setState(() {
                                myLocation = _searchController.text.isNotEmpty
                                    ? LatLng(
                                        position.target.latitude,
                                        position.target.longitude,
                                      )
                                    : myLocation;
                              });
                            },
                            onCameraIdle: () async {
                              FocusManager.instance.primaryFocus?.unfocus();
                              //user dragged map
                              if (isMapDragged!) {
                                final GoogleMapController controller =
                                    await _controller.future;

                                myLocation = await controller.getLatLng(
                                  ScreenCoordinate(
                                    x: (MediaQuery.of(context).size.width * 0.5)
                                        .floor(),
                                    y: ((MediaQuery.of(context).size.height) *
                                            0.70 /
                                            2)
                                        .floor(),
                                  ),
                                );
                              } else {
                                isMapDragged = true;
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
                            top: MediaQuery.of(context).size.width * 0.5 - 25,
                            left: MediaQuery.of(context).size.width * 0.5 - 25,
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
                                    offset: const Offset(
                                        0, 25), // changes position of shadow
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
                  ),

                  Positioned(
                    top: 50,
                    child: SizedBox(
                      height: 70,
                      width: MediaQuery.of(context).size.width,
                      child: autoCompleteTextField(),
                    ),
                  ),
                  Positioned(
                      bottom: 20,
                      right: 20,
                      child: sendImageButton("location", onTap: () {
                        Navigator.of(context).pop();
                      })),
                  Positioned(left: 20, bottom: 20, child: personNameCard())
                  //map
                ],
              ));
        });
  }

  autoCompleteTextField() => GooglePlaceAutoCompleteTextField(
        textEditingController: _searchController,
        googleAPIKey: dotenv.env['GOOGLE_MAP_API_KEY']!, showError: false,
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
        boxDecoration: BoxDecoration(border: null),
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

          FocusManager.instance.primaryFocus?.unfocus();

          setState(() {
            _searchController.text = prediction.description!;
          });
        }, // this callback is called when isLatLngRzequired is true

        //if user searched the location then it would take that location, if he drags it, it would detect location from the map.
        itemClick: (Prediction prediction) {
          isMapDragged = false;
          _searchController.text = prediction.description!;
          FocusManager.instance.primaryFocus?.unfocus();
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
                contentPadding: EdgeInsets.all(0),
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
              Container(
                  padding: EdgeInsets.only(bottom: 60),
                  child: const Center(
                      child: Icon(
                    Icons.insert_drive_file,
                    color: ColorConsts.kBodyTextColor,
                    size: 200,
                  ))),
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
                    child: PageView.builder(
                      itemCount: image.length,
                      onPageChanged: (index) {
                        setState(() {
                          currentIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return PhotoView(
                          imageProvider: FileImage(File(image[index].path)),
                          minScale: PhotoViewComputedScale.contained * 0.9,
                          maxScale: PhotoViewComputedScale.covered * 2,
                          enableRotation: true,
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: InkWell(
                      onTap: () {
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
                    child: Container(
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
                                  margin: EdgeInsets.only(right: 5),
                                  height: 45,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                        AlignmentConstants.borderRadius),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                        AlignmentConstants.borderRadius),
                                    child: Image.file(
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
                                          if (currentIndex >= image.length) {
                                            currentIndex = image.length - 1;
                                          }
                                          if (image.isEmpty) {
                                            Navigator.of(context).pop();
                                          }
                                        });
                                      },
                                      child: Container(
                                        width: 50,
                                        margin: EdgeInsets.only(right: 5),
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
          CircleAvatar(
            radius: 10,
            backgroundImage: NetworkImage(widget.avatar!),
          ),
          const SizedBox(
              width: 8.0), // Adds some space between the avatar and the name
          Text(widget.name!,
              style: AppStyles.captionBold(color: ColorConsts.kBodyTextColor)),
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
              filePicked!.paths.first!, widget.chatId, context);
        } else if (type == "location") {
          final message = Message(
            message: "${myLocation!.latitude},${myLocation!.longitude}",
            seen: false,
            type: "location",
            chatId: widget.chatId,
            seenByUser: false,
          );
          print(message.message);
          await messagingController.sendMessage(message);
          EasyLoading.dismiss();
         setState(() {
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
  // Widget mapTile(bool isMe, ){
  //   return  Obx(() => Container(
  //         // key: Key(widget.index.toString()),
  //         margin: const EdgeInsets.symmetric(vertical: 10),
  //         child: Row(
  //           crossAxisAlignment: CrossAxisAlignment.end,
  //           mainAxisAlignment:
  //               isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
  //           children: [
  //             if (!isMe &&
  //                 '${messagingController.messages[index!].userId!.profilePhoto}' !=
  //                     '')
  //               showProfileImage(
  //                   '${messagingController.messages[index!].userId!.profilePhoto}'),
  //             const SizedBox(width: 10),
  //             InkWell(
  //               onTap: () {
  //                 PersistentNavBarNavigator.pushNewScreen(context,
  //                     screen: MapViewScreen(
  //                       myLocation:
  //                           messagingController.messages[index!].latlng!,
  //                     ));
  //               },
  //               child: Container(
  //                 height: MediaQuery.of(context).size.height * 0.3,
  //                 width: MediaQuery.of(context).size.width * 0.5,
  //                 color: ColorConsts.kCardsColor,
  //                 child: Stack(
  //                   children: <Widget>[
  //                     gms.GoogleMap(
  //                       key: ValueKey(widget.index), // Ensure a unique key
  //                       mapType: gms.MapType.normal,
  //                       liteModeEnabled: false,
  //                       initialCameraPosition: widget.cameraPosition!,
  //                       mapToolbarEnabled: false,
  //                       myLocationEnabled: false,
  //                       myLocationButtonEnabled: false,
  //                       buildingsEnabled: false,
  //                       scrollGesturesEnabled: false,
  //                       zoomControlsEnabled: false,
  //                       zoomGesturesEnabled: true,
  //                       cameraTargetBounds: gms.CameraTargetBounds.unbounded,

  //                       onMapCreated: (gms.GoogleMapController controller) {
  //                         _controller.complete(controller);
  //                         _moveCamera();
  //                       },
  //                     ),

  //                     //pick icon in center
  //                     Container(
  //                       alignment: Alignment.center,
  //                       height: MediaQuery.of(context).size.height * 0.3,
  //                       width: MediaQuery.of(context).size.width * 0.5,
  //                       child: Container(
  //                         height: 50,
  //                         width: 50,
  //                         decoration: BoxDecoration(
  //                           borderRadius: BorderRadius.circular(50),
  //                           //little shadow
  //                           boxShadow: [
  //                             BoxShadow(
  //                               color: Colors.black.withOpacity(0.3),
  //                               spreadRadius: 0.5,
  //                               blurRadius: 10,
  //                               offset: const Offset(
  //                                   0, 25), // changes position of shadow
  //                             ),
  //                           ],
  //                         ),
  //                         child: const Icon(
  //                           Icons.location_on,
  //                           size: 40,
  //                           color: ColorConsts.kCancelButtonColor,
  //                         ),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //             const SizedBox(width: 10),
  //             if (widget.isMe &&
  //                 '${chatController.messages[widget.index!].userId!.profilePhoto}' !=
  //                     '')
  //               showProfileImage(
  //                   '${chatController.messages[widget.index!].userId!.profilePhoto}'),
  //           ],
  //         ),
  //       ));

  // }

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
  "booking_revision_request"
];
