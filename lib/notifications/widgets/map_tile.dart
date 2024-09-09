import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gms;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/bookings/create-booking/widgets/location-view-screen.dart';
import 'package:nyoko/notifications/messages/messaging-controller.dart';
import 'package:nyoko/notifications/widgets/message.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

class MapTile extends StatelessWidget {
  bool isMe;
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
  MessagingController chatController = Get.find();
  late final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();

  Future<void> _goToTheLake() async {
    final GoogleMapController controller = await _controller.future;
    await controller
        .animateCamera(CameraUpdate.newCameraPosition(cameraPosition!));
  }

  @override
  Widget build(BuildContext context) {
    _goToTheLake();
    return Obx(() => Container(
          key: Key(index.toString()),
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment:
                isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (!isMe &&
                  '${chatController.messages[index!].userId!.profilePhoto}' !=
                      '')
                showProfileImage(
                    '${chatController.messages[index!].userId!.profilePhoto}'),
              const SizedBox(width: 10),
              InkWell(
                onTap: () {
                  PersistentNavBarNavigator.pushNewScreen(context,
                      screen: MapViewScreen(
                        myLocation: chatController.messages[index!].latlng!,
                      ));
                },
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.3,
                  width: MediaQuery.of(context).size.width * 0.5,
                  color: ColorConsts.kCardsColor,
                  child: Stack(
                    children: <Widget>[
                      gms.GoogleMap(
                        key: ValueKey(chatController.messages[index!]
                            .latlng), // Unique key based on location

                        mapType: gms.MapType.normal,
                        liteModeEnabled: false,
                        initialCameraPosition: cameraPosition!,
                        mapToolbarEnabled: false,
                        myLocationEnabled: false,
                        myLocationButtonEnabled: false,
                        buildingsEnabled: false,
                        scrollGesturesEnabled: false,
                        onMapCreated: (GoogleMapController controller) {
                          _controller.complete(controller);
                        },
                        zoomControlsEnabled: false,
                        // zoomGesturesEnabled: true,
                        cameraTargetBounds: gms.CameraTargetBounds.unbounded,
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
              if (isMe &&
                  '${chatController.messages[index!].userId!.profilePhoto}' !=
                      '')
                showProfileImage(
                    '${chatController.messages[index!].userId!.profilePhoto}'),
            ],
          ),
        ));
  }
}
