import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/screens/bookings/widgets/packagedetail.dart';
import 'package:shimmer/shimmer.dart';

class PackagesSlider extends StatefulWidget {
  List<BookingItem>? bookingItem;

  PackagesSlider({super.key, this.bookingItem});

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
        Container(
          height: 480,
          child: PageView(
            onPageChanged: (i) {
              setState(() {
                _activePage = i;
              });
            },
            controller: controller,
            scrollDirection: Axis.horizontal,
            children: widget.bookingItem!.map((i) {
              return Builder(
                builder: (BuildContext context) {
                  return packageCardProfile(
                    image: i.coverImage ?? '',
                    title: i.name!.length > 20
                        ? '${i.name!.substring(0, 20)}...'
                        : i.name ?? '',
                    price: i.price ?? '',
                    category: i.catagoryId!.name ?? '',
                    location: i.bookingLocations![0].address ?? '',
                    about: i.description ?? '',
                    onPressed: () => {
                      //show bottom sheet for package details
                      showModalBottomSheet(
                        isScrollControlled: true,
                        context: context,
                        backgroundColor: ColorConsts.kCardsColor,
                        constraints: BoxConstraints(),
                        shape: const RoundedRectangleBorder(
                          // <-- SEE HERE
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        builder: (context) => PackageDetails(bookingItem: i),
                      )
                    },
                  );
                },
              );
            }).toList(
              growable: false,
            ),
          ),
        ),
        Container(
            padding: EdgeInsets.only(top: 0),
            color: Colors.black54,
            child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List<Widget>.generate(
                    widget.bookingItem!.length,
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
    // return CarouselSlider(
    //   options: CarouselOptions(
    //     height: 450,
    //     viewportFraction: 1,
    //     enableInfiniteScroll: false,
    //     animateToClosest: false,
    //     autoPlay: false,
    //     autoPlayInterval: const Duration(seconds: 15),
    //     autoPlayAnimationDuration: const Duration(milliseconds: 800),
    //     autoPlayCurve: Curves.easeInOutSine,
    //     padEnds: true,
    //     enlargeCenterPage: false,
    //     scrollDirection: Axis.horizontal,
    //   ),
    //   items: bookingItem.map((i) {
    //     return Builder(
    //       builder: (BuildContext context) {
    //         return packageCardProfile(
    //           image: i.coverImage ?? '',
    //           title: i.name!.length > 20
    //               ? '${i.name!.substring(0, 20)}...'
    //               : i.name ?? '',
    //           price: i.price ?? '',
    //           category: i.catagoryId!.name ?? '',
    //           location: i.bookingLocations![0].address ?? '',
    //           about: i.description ?? '',
    //           onPressed: () => {
    //             //show bottom sheet for package details
    //             showModalBottomSheet(
    //               isScrollControlled: true,
    //               context: context,
    //               backgroundColor: ColorConsts.kCardsColor,
    //               constraints: BoxConstraints(),
    //               shape: const RoundedRectangleBorder(
    //                 // <-- SEE HERE
    //                 borderRadius: BorderRadius.vertical(
    //                   top: Radius.circular(20),
    //                 ),
    //               ),
    //               builder: (context) => PackageDetails(bookingItem: i),
    //             )
    //           },
    //         );
    //       },
    //     );
    //   }).toList(
    //     growable: false,
    //   ),
    // );
  }
}

Widget packageCardProfile({
  required String title,
  required String category,
  required String price,
  required String image,
  required String about,
  required String location,
  required Function() onPressed,
}) {
  return GestureDetector(
    onTap: onPressed,
    child: Container(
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
    ),
  );
}
