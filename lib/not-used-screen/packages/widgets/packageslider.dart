import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/models/photogapherProfile.dart';

class PackagesSlider extends StatefulWidget {
  final PhotographerFullProfile? photographerFullProfile;
  int? bookingId;
  int chatId;
  int? photoshootDetailId;
  PackagesSlider({
    super.key,
    required this.chatId,
    required this.photoshootDetailId,
    this.bookingId,
    this.photographerFullProfile,
  });

  @override
  State<PackagesSlider> createState() => _PackagesSliderState();
}

class _PackagesSliderState extends State<PackagesSlider> {
  int _activePage = 0;
  PageController controller = PageController();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 480,
          child: PageView(
              onPageChanged: (i) {
                setState(() {
                  _activePage = i;
                });
              },
              controller: controller,
              scrollDirection: Axis.horizontal,
              children: widget.photographerFullProfile!.bookingItems!
                  .asMap()
                  .map((i, element) => MapEntry(i, Builder(
                        builder: (BuildContext context) {
                          String address = '';
                          if (element.bookingLocations == null ||
                              element.bookingLocations!.isEmpty) {
                            address = 'No location added';
                          } else {
                            address =
                                element.bookingLocations![0].address ?? '';
                          }
                          return GestureDetector(
                            onTap: () {
                              var currentPath = GoRouter.of(context)
                                  .routerDelegate
                                  .currentConfiguration
                                  .fullPath
                                  .replaceAll(
                                      ":photographerId",
                                      encodeBookingId(
                                          element.photographerId!.toString()));
                              currentPath = currentPath.replaceAll(
                                  ":index", encodeBookingId("0"));
                              if (widget.bookingId != null) {
                                currentPath = currentPath.replaceAll(
                                    ":id",
                                    encodeBookingId(
                                        widget.bookingId!.toString()));
                              }
                              if (widget.chatId != 0) {
                                currentPath = currentPath.replaceAll(
                                    ":id",
                                    encodeBookingId(widget
                                        .photographerFullProfile!.id
                                        .toString()));
                                currentPath = currentPath.replaceFirst(
                                    ":chatId",
                                    encodeBookingId(widget.chatId.toString()));
                              }
                              if (widget.photoshootDetailId != null) {
                                currentPath = currentPath.replaceAll(
                                    ":id",
                                    encodeBookingId(
                                        widget.photoshootDetailId.toString()));
                              }
                              GoRouter.of(context).go(
                                '$currentPath/${AppRoutes.packagesDetailScreen}/${encodeBookingId(element.id!.toString())}',
                              );
                            },
                            child: packageCardProfile(
                              image: element.coverImage ?? '',
                              title: element.name!.length > 20
                                  ? '${element.name!.substring(0, 20)}...'
                                  : element.name ?? '',
                              price: element.price ?? '',
                              category: element.catagoryId!.name ?? '',
                              location: address,
                              about: element.description ?? '',
                              // onPressed: () => {
                              //show bottom sheet for package details
                              // showModalBottomSheet(
                              //   useSafeArea: true,
                              //   isScrollControlled: true,
                              //   context: context,
                              //   backgroundColor: ColorConsts.kCardsColor,
                              //   constraints: const BoxConstraints(),
                              //   shape: const RoundedRectangleBorder(
                              //     // <-- SEE HERE
                              //     borderRadius: BorderRadius.vertical(
                              //       top: Radius.circular(20),
                              //     ),
                              //   ),
                              //   builder: (context) => PackageDetails(
                              //       photographerFullProfile:
                              //           widget.photographerFullProfile,
                              //       index: i),
                              // )
                            ),
                          );
                        },
                      )))
                  .values
                  .toList()),
        ),
        if (widget.photographerFullProfile!.bookingItems!.length > 1)
          Container(
              padding: const EdgeInsets.only(top: 0),
              color: Colors.black54,
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List<Widget>.generate(
                      widget.photographerFullProfile!.bookingItems!.length,
                      (index) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: InkWell(
                              onTap: () {
                                controller.animateToPage(index,
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeIn);
                              },
                              child: CircleAvatar(
                                radius: _activePage == index ? 4 : 2,
                                backgroundColor: _activePage == index
                                    ? ColorConsts.kTextColor
                                    : Colors.grey,
                              ),
                            ),
                          )))),
      ],
    );
  }
}

Widget packageCardProfile({
  required String title,
  required String category,
  required String price,
  required String image,
  required String about,
  required String location,
}) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
    decoration: const BoxDecoration(
      border: Border.fromBorderSide(
        BorderSide(
          color: ColorConsts.kCardsColor,
          width: 2,
        ),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        imageLoader(
          image,
          height: 300,
          width: Get.width,
          fit: BoxFit.cover,
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: kFontFamily,
                ),
              ),
              Text(
                price,
                style: const TextStyle(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: kFontFamily,
                ),
              ),
            ],
          ),
        ),
        const Divider(
          color: ColorConsts.kCardsColor,
          thickness: 2,
        ),
        //details text 3 line with ellipsis
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            about,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ColorConsts.kBodyTextColor,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              fontFamily: kFontFamily,
            ),
          ),
        ),
      ],
    ),
  );
}
