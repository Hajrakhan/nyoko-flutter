import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/functions/image_picker.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/messages/Widgets/show_messages.dart';
import 'package:nyoko/notifications/messages/messaging-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';

import 'package:photo_view/photo_view.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class MessagingScreenWeb extends StatefulWidget {
  final int chatId;
  String? name;
  final int? id;
  String? avatar;
  bool? inInbox;
  MessagingScreenWeb(
      {super.key,
      required this.chatId,
      this.name,
      this.avatar,
      this.id,
      this.inInbox});

  @override
  State<MessagingScreenWeb> createState() => _MessagingScreenState();
}

class _MessagingScreenState extends State<MessagingScreenWeb> {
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
    super.initState();
    loadMessages();
  }

  loadMessages() {
    messagingController.initMessagesPagingController();
    messagingController.messagesPagingController.value
        .addPageRequestListener((pageKey) {
      if (messagingController.currentChatId.value != 0) {
        messagingController.getPaginatedMessages(
            pageKey, messagingController.currentChatId.value);
      }
    });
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
  void dispose() {
    messagingController.disconnectFromChat();
    print('dispise');
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant oldWidget) {
    super.didUpdateWidget(oldWidget);
    messagingController.currentChatId.value = widget.chatId;

    loadMessages();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    messagingController.currentChatId.value = widget.chatId;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    widget.avatar != null && widget.avatar != ''
                        ? ClipOval(
                            child: imageLoader(
                              widget.avatar!,
                              height: 80,
                              width: 80,
                              fit: BoxFit.cover,
                              borderRadius: [12, 12, 12, 12],
                            ),
                          )
                        : defaultUserIcon(size: 30),
                    const SizedBox(
                      width: 20,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${widget.name}'.capitalize!,
                            style: WebStyles.h6Bold()),
                        Text(messagingController.connectingToChat.value,
                            style: WebStyles.h8(ColorConsts.kBodyTextColor)),
                      ],
                    ),
                  ],
                ),
                Container(
                  width: MediaQuery.of(context).size.width * 0.12,
                  child: WebbuttonCustom(
                      title: "View Profile",
                      onPressed: () {
                        HomeController()
                            .openPhotographerProfile(context, widget.id, true);
                      },
                      context: context),
                )
              ],
            ),
          ),
          const Divider(
            color: ColorConsts.kCardsColor,
            thickness: 1,
            height: 0,
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                bottomsheets = false;
              });
            },
            child: Container(
              width: !widget.inInbox!
                  ? double.infinity
                  : MediaQuery.of(context).size.width * 0.53,
              height: MediaQuery.of(context).size.height * 0.72,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: showMessages(widget.chatId, messagingController,
                        widget.name ?? '', true),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      color: ColorConsts.kCardsColor,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.04,
                          child: InkWell(
                              child: const Icon(Icons.add, color: Colors.white),
                              onTap: () => {
                                    FocusScope.of(context).unfocus(),
                                    setState(() {
                                      bottomsheets = true;
                                    })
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
        ],
      ),
    );
  }

  Widget textField() {
    final FocusNode _focusNode1 = FocusNode();
    return KeyboardListener(
      focusNode: _focusNode1,
      autofocus: true,
      onKeyEvent: (event) async {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.enter) {
          // Prevent the cursor from moving to the next line
          if (_messageController.text.isNotEmpty) {
            final message = Message(
              message: _messageController.text,
              seen: false,
              chatId: widget.chatId,
              seenByUser: false,
              type: "text",
            );

            setState(() {
              _messageController.clear();
            });

            await messagingController.sendMessage(message);
            _focusNode.requestFocus();
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        height: 35,
        width: widget.inInbox!
            ? MediaQuery.of(context).size.width * 0.44
            : MediaQuery.of(context).size.width * 0.73,
        child: TextFormField(
          textCapitalization: TextCapitalization.sentences,
          controller: _messageController,
          readOnly: isLoading,
          autofocus: true,
          maxLines: 1, // Prevent multi-line input
          maxLength: 1000,
          focusNode: _focusNode,
          textInputAction: TextInputAction.send, // Change enter behavior
          onFieldSubmitted: (value) async {
            if (_messageController.text.isNotEmpty) {
              final message = Message(
                message: _messageController.text,
                seen: false,
                chatId: widget.chatId,
                seenByUser: false,
                type: "text",
              );

              setState(() {
                _messageController.clear();
              });

              await messagingController.sendMessage(message);
            }
          },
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
          validator: Validators.messageValidation,
        ),
      ),
    );
  }

  Widget sendButton(String? type) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.05,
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
              _showImagePreview(
                context,
              );
            }
          }
        }
      });
    }
  }

  selectFileFromDocument() async {
    bool? temp = kIsWeb ?? await checkForPermissions(context);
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
        final size = result.files.first.size;
        if (_sizeKbs > maxSizeKbs) {
          showSnackBar(
              "Unable to send file as the file size is greater than 16mb.",
              false,
              context);
        } else {
          filePicked = result;
          _showPDFPreview(context, result);
        }
      }
    }
  }

  selectLocation() {
    return showDialog(
        context: context,
        barrierColor: Colors.black.withOpacity(0.9),
        builder: (BuildContext context) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: Colors.transparent,
            body: GestureDetector(
              onTap: () {
                _locationFocusNode.unfocus();
              },
              child: LayoutBuilder(builder: (context, constraints) {
                return Dialog(
                  backgroundColor: Colors.transparent,
                  insetPadding: const EdgeInsets.only(bottom: 70),
                  child: SingleChildScrollView(
                    child: Stack(
                      children: [
                        Container(
                          height: constraints.maxHeight * 0.9,
                          width: constraints.maxWidth,
                        ),
                        Positioned(
                            top: 10,
                            left: 10,
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width,
                              child: Row(children: [
                                Expanded(
                                  flex: 1,
                                  child: InkWell(
                                      onTap: () {
                                        Navigator.of(context).pop();

                                        setState(() {
                                          myLocation = const LatLng(
                                              25.270192, 51.528550);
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
                                  cameraTargetBounds:
                                      CameraTargetBounds.unbounded,
                                  onCameraMove: (position) async {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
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
                                  onCameraIdle: () async {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                    //user dragged map
                                    if (isMapDragged) {
                                      final GoogleMapController controller =
                                          await _controller.future;

                                      myLocation = await controller.getLatLng(
                                        ScreenCoordinate(
                                          x: (MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.5)
                                              .floor(),
                                          y: ((MediaQuery.of(context)
                                                      .size
                                                      .height) *
                                                  0.70 /
                                                  2)
                                              .floor(),
                                        ),
                                      );
                                    } else {
                                      isMapDragged = true;
                                    }
                                  },
                                  onMapCreated:
                                      (GoogleMapController controller) {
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
                                  left:
                                      MediaQuery.of(context).size.width * 0.5 -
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
                        ),

                        Positioned(
                          top: 50,
                          child: SizedBox(
                            height: 70,
                            width: MediaQuery.of(context).size.width,
                            child: autoCompleteTextField(_locationFocusNode),
                          ),
                        ),
                        Positioned(
                            bottom: 20,
                            right: 0,
                            child: sendImageButton("location", onTap: () {
                              Navigator.of(context).pop();
                            })),
                        Positioned(
                            left: 20, bottom: 20, child: personNameCard())
                        //map
                      ],
                    ),
                  ),
                );
              }),
            ),
          );
        });
  }

  autoCompleteTextField(FocusNode focus) => GooglePlaceAutoCompleteTextField(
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

    showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
            backgroundColor: ColorConsts.popupColor,
            content: StatefulBuilder(
              builder: (context, setState) {
                return SizedBox(
                  width: MediaQuery.of(context).size.width * 0.5,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          WebReusedWidgets().backButton(context),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.only(bottom: 60),
                            child: kIsWeb
                                ? Container(
                                    height: MediaQuery.of(context).size.height *
                                        0.7,
                                    child: SfPdfViewer.memory(
                                      imageFile.files.first.bytes!,
                                      key: _pdfViewerKey,
                                    ),
                                  )
                                : SfPdfViewer.file(
                                    File(filePicked!.paths.first!),
                                    key: _pdfViewerKey,
                                  ),
                          ),
                          Positioned(
                              bottom: 20,
                              right: 0,
                              child: sendImageButton("doc", onTap: () {
                                Navigator.of(context).pop();
                              })),
                          Positioned(
                              left: 20, bottom: 20, child: personNameCard())
                        ],
                      )
                    ],
                  ),
                );
              },
            )));
  }

  void _showImagePreview(
    BuildContext context,
  ) {
    final yourScrollController = ScrollController();
    const maxKb = 19 * 1024; // 19mb

    showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
            backgroundColor: ColorConsts.popupColor,
            content: StatefulBuilder(builder: (context, setState) {
              return SizedBox(
                width: MediaQuery.of(context).size.width * 0.4,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        WebReusedWidgets().backButton(context),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Flexible(
                      child: ScrollbarTheme(
                        data: ScrollbarThemeData(
                          thumbColor: WidgetStateProperty.all(
                              ColorConsts.kBackgroundColor),
                          radius: const Radius.circular(20),
                        ),
                        child: RawScrollbar(
                            thumbColor: ColorConsts.kCardsColor,
                            radius: const Radius.circular(20),
                            thumbVisibility: true,
                            controller: yourScrollController,
                            thickness: 10,
                            trackVisibility: true,
                            child: Stack(
                              children: [
                                Container(
                                  color: Colors.black.withOpacity(0.8),
                                  padding: const EdgeInsets.only(
                                      bottom:
                                          120), // Adjust for preview at the bottom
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
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                    ),
                                                    child: Image.network(
                                                      image[currentIndex].path,
                                                      fit: BoxFit.fitWidth,
                                                    ),
                                                  )
                                                : PhotoView(
                                                    imageProvider: FileImage(
                                                        File(
                                                            image[index].path)),
                                                    minScale:
                                                        PhotoViewComputedScale
                                                                .contained *
                                                            0.9,
                                                    maxScale:
                                                        PhotoViewComputedScale
                                                                .covered *
                                                            2,
                                                    enableRotation: true,
                                                  );
                                          },
                                        )
                                      : const Center(
                                          child: Text(
                                            'No images to display',
                                            style:
                                                TextStyle(color: Colors.white),
                                          ),
                                        ),
                                ),
                                Positioned(
                                    bottom: 20,
                                    right: 0,
                                    child: sendImageButton("image", onTap: () {
                                      Navigator.of(context).pop();
                                    })),
                                Positioned(
                                    left: 20,
                                    bottom: 20,
                                    child: personNameCard()),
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
                                                margin: const EdgeInsets.only(
                                                    right: 5),
                                                height: 45,
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          AlignmentConstants
                                                              .borderRadius),
                                                ),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          AlignmentConstants
                                                              .borderRadius),
                                                  child: kIsWeb
                                                      ? Image.network(
                                                          image[index].path,
                                                          fit: BoxFit.cover,
                                                        )
                                                      : Image.file(
                                                          File(image[index]
                                                              .path),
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
                                                          Navigator.of(context)
                                                              .pop();
                                                        } else {
                                                          currentIndex =
                                                              image.length - 1;
                                                        }
                                                      });
                                                    },
                                                    child: Container(
                                                      width: 50,
                                                      margin:
                                                          const EdgeInsets.only(
                                                              right: 5),
                                                      height: 45,
                                                      alignment:
                                                          Alignment.center,
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                                AlignmentConstants
                                                                    .borderRadius),
                                                        border: Border.all(
                                                          color: ColorConsts
                                                              .kBodyTextColor,
                                                          width: 1,
                                                        ),
                                                        color: Colors.black
                                                            .withOpacity(0.5),
                                                      ),
                                                      child: const Icon(
                                                        Icons.delete_outline,
                                                        color: ColorConsts
                                                            .kBodyTextColor,
                                                        size: 35,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              //size of image
                                              if (image.isNotEmpty && !kIsWeb)
                                                Positioned(
                                                  top: 20,
                                                  right: 20,
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10,
                                                        vertical: 5),
                                                    decoration: BoxDecoration(
                                                      color: maxKb >
                                                              File(image[currentIndex]
                                                                          .path)
                                                                      .lengthSync() ~/
                                                                  1024
                                                          ? Colors.black
                                                              .withOpacity(0.5)
                                                          : Colors.red
                                                              .withOpacity(0.5),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                    ),
                                                    child: Text(
                                                      File(image[currentIndex]
                                                                          .path)
                                                                      .lengthSync() ~/
                                                                  1024 >
                                                              1024
                                                          ? "${(File(image[currentIndex].path).lengthSync() ~/ 1024 / 1024).toStringAsFixed(2)}mb"
                                                          : "${File(image[currentIndex].path).lengthSync() ~/ 1024}kb",
                                                      style: AppStyles.h10(
                                                          color: ColorConsts
                                                              .kBodyTextColor),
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
                            )),
                      ),
                    )
                  ],
                ),
              );
            })));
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
