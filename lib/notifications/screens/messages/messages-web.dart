import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/env_file.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/autocompletetextfieldplaces.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/functions/image_picker.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/models/prediction.dart';
import 'package:nyoko/notifications/screens/messages/Widgets/show_messages.dart';
import 'package:nyoko/notifications/screens/messages/messaging-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';

import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class MessagingScreenWeb extends StatefulWidget {
  MessagingScreenWeb(
      {super.key,
      required this.chatId,
      this.name,
      this.avatar,
      this.id,
      this.inInbox});
  final int chatId;
  String? name;
  final int? id;
  String? avatar;
  bool? inInbox;

  @override
  State<MessagingScreenWeb> createState() => _MState();
}

class _MState extends State<MessagingScreenWeb> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: MyAppBar(),
        body: Container(
          padding: EdgeInsets.symmetric(
              horizontal: AlignmentConstants.getHorizontalPaddingWeb(context)),
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height * 0.9,
          child: MessagingWebWidget(
            onPressed: () {},
            inInbox: false,
            id: widget.id,
            chatId: widget.chatId,
          ),
        ));
  }
}

class MessagingWebWidget extends StatefulWidget {
  final int chatId;
  String? name;
  final int? id;
  String? avatar;
  bool? inInbox;
  Function()? onPressed;

  MessagingWebWidget(
      {super.key,
      required this.chatId,
      required this.onPressed,
      this.name,
      this.avatar,
      this.id,
      this.inInbox});

  @override
  State<MessagingWebWidget> createState() => _MessagingScreenState();
}

class _MessagingScreenState extends State<MessagingWebWidget> {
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

  final yourScrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    if (widget.name == null) {
      _fetchUserData();
      EasyLoading.show(status: 'Loading...');
    }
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
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chatId != widget.chatId) {
      messagingController.currentChatId.value = widget.chatId;
      loadMessages();
    }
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
            padding: const EdgeInsets.all(10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    widget.avatar != null && widget.avatar != ''
                        ? ClipOval(
                            child: imageLoader(
                              widget.avatar!,
                              height: MediaQuery.of(context).size.width * 0.037,
                              width: MediaQuery.of(context).size.width * 0.037,
                              fit: BoxFit.cover,
                              borderRadius: [12, 12, 12, 12],
                            ),
                          )
                        : defaultUserIcon(size: 25),
                    const SizedBox(
                      width: 15,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${widget.name}'.capitalize!,
                            style: WebStyles.h8Bold(
                                ColorConsts.kHeadingsAndLogosColor)),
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
                Container(
                  width: MediaQuery.of(context).size.width * 0.1,
                  height: MediaQuery.of(context).size.height * 0.06,
                  child: WebbuttonCustom(
                      title: "View Profile",
                      onPressed: () {
                        GoRouter.of(context).go(
                            '/${AppRoutes.homeScreen}/photographer-profile/${encodeBookingId(widget.id.toString())}',
                            extra: {"fromChat": true});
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
              height: MediaQuery.of(context).size.height * 0.7,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: RawScrollbar(
                        thumbColor: ColorConsts.kCardsColor,
                        radius: const Radius.circular(20),
                        thumbVisibility: true,
                        controller: yourScrollController,
                        thickness: 10,
                        trackVisibility: true,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 15),
                          child: showMessages(
                              widget.chatId,
                              messagingController,
                              widget.name ?? '',
                              true,
                              yourScrollController),
                        )),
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
            final message = MessageModel(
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
            widget.onPressed!();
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
              final message = MessageModel(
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
              widget.onPressed!();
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
            final message = MessageModel(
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
              widget.onPressed!();
            }
          }
        },
      ),
    );
  }

  showBottombar() {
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
              SystemErrorMessages.fileSizeExceedsLimit, false, context);
        } else {
          filePicked = result;
          _showPDFPreview(context, result);
        }
      }
    }
  }

  selectLocation() {
    double width = MediaQuery.of(context).size.width * 0.5;
    showDialog<void>(
        context: context,
        builder: (context) => CustomDialog(
            widget: Padding(
                padding: const EdgeInsets.only(top: 40.0),
                child: RawScrollbar(
                    thumbColor: ColorConsts.kCardsColor,
                    radius: const Radius.circular(20),
                    thumbVisibility: true,
                    controller: yourScrollController,
                    thickness: 10,
                    trackVisibility: true,
                    child: SingleChildScrollView(
                        controller: yourScrollController,
                        child: Padding(
                            padding: EdgeInsets.only(left: 15, right: 15),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                const Text("Send Location",
                                    style: TextStyle(
                                      fontFamily: kFontFamily,
                                      fontSize: 18,
                                      letterSpacing: -0.7,
                                      color: ColorConsts.kBodyTextColor,
                                      fontWeight: FontWeight.bold,
                                    )),
                                const SizedBox(
                                  height: 20,
                                ),
                                autoCompleteTextField(_locationFocusNode),

                                Container(
                                  margin: const EdgeInsets.only(
                                      top: 20, bottom: 20),
                                  height:
                                      MediaQuery.of(context).size.height * 0.48,
                                  width: width,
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
                                            myLocation = _searchController
                                                    .text.isNotEmpty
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
                                            final GoogleMapController
                                                controller =
                                                await _controller.future;

                                            myLocation =
                                                await controller.getLatLng(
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
                                        top:
                                            MediaQuery.of(context).size.height *
                                                    0.48 /
                                                    2 -
                                                25,
                                        left: width / 2 - 25,
                                        child: Container(
                                          height: 50,
                                          width: 50,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(50),
                                            //little shadow
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withOpacity(0.3),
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
                                            color:
                                                ColorConsts.kCancelButtonColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    personNameCard(),
                                    sendImageButton("location", onTap: () {
                                      Navigator.of(context).pop();
                                    }),
                                  ],
                                )

                                //map
                              ],
                            ))))),
            width: MediaQuery.of(context).size.width * 0.5));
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

    showDialog<void>(
        context: context,
        builder: (context) => CustomDialog(
            width: MediaQuery.of(context).size.width * 0.5,
            widget: Padding(
                padding: const EdgeInsets.only(top: 40.0),
                child: RawScrollbar(
                    thumbColor: ColorConsts.kCardsColor,
                    radius: const Radius.circular(20),
                    thumbVisibility: true,
                    controller: yourScrollController,
                    thickness: 10,
                    trackVisibility: true,
                    child: SingleChildScrollView(
                        controller: yourScrollController,
                        child: Padding(
                            padding: EdgeInsets.only(left: 15, right: 15),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Container(
                                  height:
                                      MediaQuery.of(context).size.height * 0.65,
                                  child: SfPdfViewer.memory(
                                    imageFile.files.first.bytes!,
                                    key: _pdfViewerKey,
                                  ),
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    personNameCard(),
                                    sendImageButton("doc", onTap: () {
                                      Navigator.of(context).pop();
                                    }),
                                  ],
                                )
                              ],
                            )))))));
  }

  void _showImagePreview(
    BuildContext context,
  ) {
    const maxKb = 19 * 1024; // 19mb

    showDialog<void>(
        context: context,
        builder: (context) => CustomDialog(
              widget: Padding(
                  padding: const EdgeInsets.only(top: 40.0),
                  child: RawScrollbar(
                      thumbColor: ColorConsts.kCardsColor,
                      radius: const Radius.circular(20),
                      thumbVisibility: true,
                      controller: yourScrollController,
                      thickness: 10,
                      trackVisibility: true,
                      child: SingleChildScrollView(
                          controller: yourScrollController,
                          child: Padding(
                              padding: EdgeInsets.only(left: 15, right: 15),
                              child:
                                  StatefulBuilder(builder: (context, setState) {
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: double.infinity,
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.60,
                                      child: image.isNotEmpty
                                          ? PageView.builder(
                                              itemCount: image.length,
                                              onPageChanged: (index) {
                                                setState(() {
                                                  currentIndex = index;
                                                });
                                              },
                                              itemBuilder: (context, index) {
                                                return Container(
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
                                                );
                                              },
                                            )
                                          : const Center(
                                              child: Text(
                                                'No images to display',
                                                style: TextStyle(
                                                    color: Colors.white),
                                              ),
                                            ),
                                    ),
                                    SizedBox(
                                      height: 50,
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        scrollDirection: Axis.horizontal,
                                        itemCount: image.length,
                                        itemBuilder: (context, index) {
                                          return GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                currentIndex = index;
                                                print(currentIndex);
                                              });
                                            },
                                            child: Stack(
                                              children: [
                                                Container(
                                                    width: 50,
                                                    margin:
                                                        const EdgeInsets.only(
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
                                                        child: Image.network(
                                                          image[index].path,
                                                          fit: BoxFit.cover,
                                                        ))),
                                                if (currentIndex == index)
                                                  Positioned(
                                                    child: GestureDetector(
                                                      onTap: () {
                                                        setState(() {
                                                          image.removeAt(index);
                                                          if (image.isEmpty) {
                                                            Navigator.of(
                                                                    context)
                                                                .pop();
                                                          } else {
                                                            currentIndex =
                                                                image.length -
                                                                    1;
                                                          }
                                                        });
                                                      },
                                                      child: Container(
                                                        width: 50,
                                                        margin: const EdgeInsets
                                                            .only(right: 5),
                                                        height: 45,
                                                        alignment:
                                                            Alignment.center,
                                                        decoration:
                                                            BoxDecoration(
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
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        personNameCard(),
                                        sendImageButton("image", onTap: () {
                                          Navigator.of(context).pop();
                                        }),
                                      ],
                                    )
                                  ],
                                );
                              }))))),
              width: MediaQuery.of(context).size.width * 0.45,
            ));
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
          final message = MessageModel(
            message: "${myLocation!.latitude},${myLocation!.longitude}",
            seen: false,
            type: "location",
            chatId: widget.chatId,
            seenByUser: false,
          );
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
      child: const CircleAvatar(
        backgroundColor: ColorConsts.kBodyTextColor,
        child: ClipOval(
          child: Icon(Icons.send, color: ColorConsts.blackColor),
        ),
      ),
    );
  }
}
