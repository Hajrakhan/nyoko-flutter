import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gms;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/bookings/booking-detail/screens/map-view-screen.dart';
import 'package:nyoko/notifications/messages/messaging-controller.dart';
import 'package:nyoko/notifications/widgets/message.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

class MapTile extends StatefulWidget {
  final bool isMe;
  int? index;
  CameraPosition? cameraPosition;
  LatLng? latLng;

  MapTile({
    super.key,
    this.latLng,
    this.cameraPosition,
    this.index,
    required this.isMe,
  });

  @override
  State<MapTile> createState() => _MapTileState();
}

class _MapTileState extends State<MapTile> {
  final Completer<gms.GoogleMapController> _controller =
      Completer<gms.GoogleMapController>();

  MessagingController chatController = Get.find();

  // @override
  // void dispose() {
  //   // Dispose of the GoogleMapController when the widget is disposed
  //   _controller.future.then((controller) => controller.dispose());
  //   super.dispose();
  // }

  // @override
  // void initState() {
  //   print('in init');
  //   setState(() {
  //     widget.cameraPosition = CameraPosition(
  //       target: chatController.messages[widget.index!].latlng!,
  //       zoom: 15,
  //     );
  //   });
  //   _moveCamera();
  //   super.initState();
  // }

  // Future<void> _moveCamera() async {
  //   final gms.GoogleMapController controller = await _controller.future;
  //   controller.moveCamera(
  //     gms.CameraUpdate.newCameraPosition(
  //       gms.CameraPosition(
  //         target: chatController.messages[widget.index!].latlng!,
  //         zoom: 15,
  //       ),
  //     ),
  //   // );
  // }

  @override
  Widget build(BuildContext context) {
    print(
        "${widget.index} : ${chatController.messages[widget.index!].latlng!}");
    return Obx(() => Container(
          key: Key(widget.index.toString()),
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment:
                widget.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (!widget.isMe &&
                  '${chatController.messages[widget.index!].userId!.profilePhoto}' !=
                      '')
                showProfileImage(
                    '${chatController.messages[widget.index!].userId!.profilePhoto}'),
              const SizedBox(width: 10),
              InkWell(
                onTap: () {
                  PersistentNavBarNavigator.pushNewScreen(context,
                      screen: MapViewScreen(
                        myLocation:
                            chatController.messages[widget.index!].latlng!,
                      ));
                },
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.3,
                  width: MediaQuery.of(context).size.width * 0.5,
                  color: ColorConsts.kCardsColor,
                  child: Stack(
                    children: <Widget>[
                      gms.GoogleMap(
                        key: ValueKey(widget.index), // Ensure a unique key
                        mapType: gms.MapType.normal,
                        liteModeEnabled: false,
                        initialCameraPosition: widget.cameraPosition!,
                        mapToolbarEnabled: false,
                        myLocationEnabled: false,
                        myLocationButtonEnabled: false,
                        buildingsEnabled: false,
                        scrollGesturesEnabled: false,
                        zoomControlsEnabled: false,
                        // zoomGesturesEnabled: true,
                        cameraTargetBounds: gms.CameraTargetBounds.unbounded,

                        // onMapCreated: (gms.GoogleMapController controller) {
                        //   _controller.complete(controller);
                        //   _moveCamera();
                        // },
                      ),

                      //pick icon in center
                      Container(
                        alignment: Alignment.center,
                        height: MediaQuery.of(context).size.height * 0.3,
                        width: MediaQuery.of(context).size.width * 0.5,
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
                            size: 40,
                            color: ColorConsts.kCancelButtonColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              if (widget.isMe &&
                  '${chatController.messages[widget.index!].userId!.profilePhoto}' !=
                      '')
                showProfileImage(
                    '${chatController.messages[widget.index!].userId!.profilePhoto}'),
            ],
          ),
        ));
  }
}
