import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gms;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/bookings/create-booking/widgets/location-view-screen.dart';
import 'package:nyoko/packages/notifications/screens/messages/messaging-controller.dart';
import 'package:nyoko/packages/notifications/widgets/message.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';

class MapTile extends StatelessWidget {
  final bool isMe;
  int? index;
  CameraPosition? cameraPosition;
  LatLng? latLng;
  bool? isWeb;
  MapTile({
    super.key,
    this.latLng,
    this.isWeb,
    this.cameraPosition,
    this.index,
    required this.isMe,
  });

  final MessagingController chatController = Get.find();
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();

  Future<void> _goToTheLake() async {
    if (cameraPosition != null) {
      final GoogleMapController controller = await _controller.future;
      await controller
          .animateCamera(CameraUpdate.newCameraPosition(cameraPosition!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final messages = chatController.messagesPagingController.value.itemList;
      if (messages == null || index == null || index! >= messages.length) {
        return SizedBox(); // Return an empty widget if the data is not available yet
      }

      final message = messages[index!];
      final userId = message.userId;

      return Container(
        key: Key(index.toString()),
        margin: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isMe &&
                userId?.profilePhoto != null &&
                userId!.profilePhoto!.isNotEmpty)
              showProfileImage(userId.profilePhoto),
            const SizedBox(width: 10),
            InkWell(
              onTap: () {
                if (message.latlng != null) {
                  PersistentNavBarNavigator.pushNewScreen(
                    context,
                    screen: MapViewScreen(myLocation: message.latlng!),
                  );
                }
              },
              child: Container(
                height: MediaQuery.of(context).size.height * 0.3,
                width: isWeb!
                    ? MediaQuery.of(context).size.width * 0.23
                    : MediaQuery.of(context).size.width * 0.5,
                color: ColorConsts.kCardsColor,
                child: Stack(
                  children: <Widget>[
                    if (message.latlng != null)
                      gms.GoogleMap(
                        key: ValueKey(message.latlng),
                        mapType: gms.MapType.normal,
                        liteModeEnabled: false,
                        initialCameraPosition: cameraPosition ??
                            CameraPosition(target: message.latlng!, zoom: 14),
                        mapToolbarEnabled: false,
                        myLocationEnabled: false,
                        myLocationButtonEnabled: false,
                        buildingsEnabled: false,
                        scrollGesturesEnabled: false,
                        onMapCreated: (GoogleMapController controller) {
                          _controller.complete(controller);
                          _goToTheLake();
                        },
                        zoomControlsEnabled: false,
                        cameraTargetBounds: gms.CameraTargetBounds.unbounded,
                      ),
                    Container(
                      alignment: Alignment.center,
                      child: Container(
                        height: 50,
                        width: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              spreadRadius: 0.5,
                              blurRadius: 10,
                              offset: const Offset(0, 25),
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
                userId?.profilePhoto != null &&
                userId!.profilePhoto!.isNotEmpty)
              showProfileImage(userId.profilePhoto),
          ],
        ),
      );
    });
  }
}
