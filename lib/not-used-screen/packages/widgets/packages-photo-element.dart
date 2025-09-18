import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/not-used-screen/packages/packages-controller.dart';
import 'package:nyoko/screens/settings/profile/controller/porfolio_controller.dart';
import 'package:shimmer/shimmer.dart';

class PackagesPortfolioElement extends StatefulWidget {
  final int id;
  final String url;
  final String thumbnail;
  final bool uploadFromGallery;
  final int index;
  const PackagesPortfolioElement(
      {super.key,
      required this.index,
      required this.uploadFromGallery,
      required this.id,
      required this.url,
      required this.thumbnail});

  @override
  State<PackagesPortfolioElement> createState() => _PortfolioElementState();
}

class _PortfolioElementState extends State<PackagesPortfolioElement> {
  bool is_loading = false;
  @override
  Widget build(BuildContext context) {
    PortfolioController portfolioController = Get.find();
    PackagesController packagesController = Get.find();

    return InkWell(
      onTap: () => {
        print(packagesController.localportfolioIds),
        setState(() {
          if (widget.uploadFromGallery) {
            packagesController.localImagesFromGallery.removeAt(widget.index);

            packagesController.localportfolioIds.remove(widget.id);
          } else {
            if (packagesController.localportfolioIds.contains(widget.id)) {
              print("Removing");
              packagesController.localportfolioIds.remove(widget.id);
              print(packagesController.localportfolioIds);
            } else {
              if (packagesController.localportfolioIds.length < 30) {
                print("adding");
                packagesController.localportfolioIds.add(widget.id);
                print(packagesController.localportfolioIds);
              } else {
                showSnackBar(
                    ValidationErrors.maxPortfolioImagesCheck, false, context);
              }
            }
          }
        }),
      },
      child: Stack(
        children: [
          CachedNetworkImage(
            imageUrl: widget.url,
            placeholder: (context, url) => Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            imageBuilder: (context, imageProvider) => Container(
              decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
                image: DecorationImage(
                  image: imageProvider,
                  fit: BoxFit.cover,
                  opacity: 1,
                ),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.grey[300],
              ),
              child: const Center(
                child: Icon(
                  Icons.error,
                  color: ColorConsts.kCardsColor,
                ),
              ),
            ),
          ),
          if (widget.uploadFromGallery == true) isSelected(),
          if (widget.uploadFromGallery == false)
            if (packagesController.localportfolioIds
                .contains(portfolioController.portfolio[widget.index].id))
              isSelected()
        ],
      ),
    );
  }

  Widget isSelected() {
    return Positioned(
      top: 10,
      left: 10,
      child: Container(
        height: 30,
        width: 30,
        decoration: BoxDecoration(
          color: ColorConsts.kCardsColor,
          borderRadius: BorderRadius.circular(50),
        ),
        child: is_loading
            ? Center(
                child: Shimmer.fromColors(
                  baseColor: Colors.white,
                  highlightColor: Colors.grey,
                  child: const Icon(
                    Icons.done,
                    color: Colors.white,
                  ),
                ),
              )
            : const Icon(
                Icons.done,
                size: 15,
                color: Colors.white,
              ),
      ),
    );
  }
}
