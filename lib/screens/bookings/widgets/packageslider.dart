import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/screens/bookings/widgets/packagedetail.dart';
import 'package:shimmer/shimmer.dart';

Widget packagesSlider(BuildContext context, List<BookingItem> bookingItem) {
  return CarouselSlider(
    options: CarouselOptions(
      aspectRatio: 9 / 16,
      viewportFraction: 0.9,
      enableInfiniteScroll: false,
      animateToClosest: false,
      height: 320.0,
      autoPlay: false,
      autoPlayInterval: const Duration(seconds: 15),
      autoPlayAnimationDuration: const Duration(milliseconds: 800),
      autoPlayCurve: Curves.easeInOutSine,
      padEnds: true,
      enlargeCenterPage: false,
      scrollDirection: Axis.horizontal,
    ),
    items: bookingItem.map((i) {
      return Builder(
        builder: (BuildContext context) {
          return packageCardProfile(
            image: i.coverImage ?? '',
            title: i.name ?? '',
            price: i.price ?? '',
            category: i.catagoryId!.name ?? '',
            location: i.bookingLocations![0].address ?? '',
            onPressed: () => {
              //show bottom sheet for package details
              showModalBottomSheet(
                backgroundColor: ColorConsts.kCardsColor,
                elevation: 50,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                isScrollControlled: true,
                useSafeArea: true,
                context: context,
                builder: (context) => PackageDetails(bookingItem: i),
              )
            },
          );
        },
      );
    }).toList(
      growable: false,
    ),
  );
}

Widget packageCardProfile({
  required String title,
  required String category,
  required String price,
  required String image,
  required String location,
  required Function() onPressed,
}) {
  return GestureDetector(
    onTap: onPressed,
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: ColorConsts.kCommonContainerColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CachedNetworkImage(
            imageUrl: image,
            imageBuilder: (context, imageProvider) => Container(
              height: 150,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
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
                  height: 150,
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
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              title,
              style: const TextStyle(
                color: ColorConsts.kHeadingsAndLogosColor,
                fontSize: 24,
                fontWeight: FontWeight.w600,
                fontFamily: kFontFamily,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  category,
                  style: const TextStyle(
                      color: ColorConsts.kBodyTextColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      fontFamily: kFontFamily,
                      letterSpacing: 1.2),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  price,
                  style: const TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: kFontFamily,
                      letterSpacing: 1.2),
                ),
              ],
            ),
          ),
          //Divider
          const Divider(
            color: ColorConsts.kCardsColor,
            thickness: 1,
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: ColorConsts.kHeadingsAndLogosColor,
                ),
                const SizedBox(width: 10),
                Flexible(
                  fit: FlexFit.loose,
                  child: Text(
                    location,
                    style: const TextStyle(
                        color: ColorConsts.kHeadingsAndLogosColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: kFontFamily,
                        letterSpacing: 1.2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    ),
  );
}
