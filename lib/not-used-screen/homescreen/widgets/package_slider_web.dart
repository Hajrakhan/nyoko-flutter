import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:shimmer/shimmer.dart';

class PackagesSliderWeb extends StatefulWidget {
  PhotographerFullProfile? photographerFullProfile;
  double? width1;
  bool? isWeb;
  int? bookingId;
  int chatId;
  PackagesSliderWeb({
    super.key,
    this.width1,
    required this.chatId,
    this.isWeb,
    this.bookingId,
    this.photographerFullProfile,
  });

  @override
  State<PackagesSliderWeb> createState() => _PackagesSliderState();
}

class _PackagesSliderState extends State<PackagesSliderWeb> {
  int _activePage = 0;
  PageController controller = PageController();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (widget.photographerFullProfile!.bookingItems!.length > 1)
          IconButton(
            icon: Icon(Icons.arrow_back_ios,
                color: _activePage == 0
                    ? ColorConsts.kBodyTextColor
                    : Colors.white),
            onPressed: () {
              if (_activePage > 0) {
                controller.previousPage(
                    duration: Duration(milliseconds: 300),
                    curve: Curves.easeIn);
              }
            },
          ),
        Container(
          height: 500,
          width: widget.width1! * 0.8,
          child: PageView(
            physics: NeverScrollableScrollPhysics(),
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
                        return GestureDetector(
                          onTap: () {
                            BookingDetailWidgets().openPackageDetailScreen(
                                widget.photographerFullProfile!.bookingItems![i]
                                    .id!
                                    .toString(),
                                context);
                            // var currentPath = GoRouter.of(context)
                            //     .routerDelegate
                            //     .currentConfiguration
                            //     .fullPath
                            //     .replaceFirst(
                            //         ':photographerId',
                            //         encodeBookingId(widget
                            //             .photographerFullProfile!.id
                            //             .toString()));
                            // currentPath = currentPath.replaceAll(
                            //     ":index", encodeBookingId("0"));

                            // if (widget.bookingId != null) {
                            //   currentPath = currentPath.replaceFirst(
                            //       ":id",
                            //       encodeBookingId(
                            //           widget.bookingId!.toString()));
                            // }
                            // if (widget.chatId! != 0) {
                            //   currentPath = currentPath.replaceAll(
                            //       ":id",
                            //       encodeBookingId(widget
                            //           .photographerFullProfile!.id
                            //           .toString()));
                            //   currentPath = currentPath.replaceFirst(":chatId",
                            //       encodeBookingId(widget.chatId.toString()));
                            // }
                            // GoRouter.of(context).go(
                            // '$currentPath/${AppRoutes.packagesDetailScreen}/${encodeBookingId(widget.photographerFullProfile!.bookingItems![i].id!.toString())}');
                          },
                          child: packageCardProfile(
                            image: element.coverImage ?? '',
                            title: element.name!.length > 20
                                ? '${element.name!.substring(0, 20)}...'
                                : element.name ?? '',
                            price: element.price ?? '',
                            category: element.catagoryId!.name ?? '',
                            about: element.description ?? '',
                          ),
                        );
                      },
                    )))
                .values
                .toList(),
          ),
        ),
        if (widget.photographerFullProfile!.bookingItems!.length > 1)
          IconButton(
            icon: Icon(Icons.arrow_forward_ios,
                color:
                    widget.photographerFullProfile!.bookingItems!.length - 1 ==
                            _activePage
                        ? ColorConsts.kBodyTextColor
                        : Colors.white),
            onPressed: () {
              if (_activePage <
                  widget.photographerFullProfile!.bookingItems!.length - 1) {
                controller.nextPage(
                    duration: Duration(milliseconds: 300),
                    curve: Curves.easeIn);
              }
            },
          ),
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
}) {
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 10),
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
        CachedNetworkImage(
          imageUrl: image,
          imageBuilder: (context, imageProvider) => Container(
            height: 300,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: imageProvider,
                fit: BoxFit.cover,
              ),
            ),
          ),
          placeholder: (context, url) => Center(
            child: Shimmer.fromColors(
              baseColor: Colors.black,
              highlightColor: Colors.grey,
              child: const SizedBox(
                height: 300,
                child: Icon(
                  Icons.image,
                  size: 50,
                ),
              ),
            ),
          ),
          errorWidget: (context, url, error) => const Icon(Icons.error),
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
        // details text 3 line with ellipsis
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
