import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/Utils/styles/package_view_style.dart';
import 'package:nyoko/models/photogapherProfile.dart';

class PackageDetails extends StatelessWidget {
  final BookingItem bookingItem;
  const PackageDetails({super.key, required this.bookingItem});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        decoration: const BoxDecoration(
          color: ColorConsts.kBackgroundColor,
          borderRadius: BorderRadius.all(
            Radius.circular(20),
          ),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        width: MediaQuery.of(context).size.width,
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //cover image
                GestureDetector(
                  onTap: () {
                    //show image in full screen using hero animation in a dialog
                    showDialog(
                        context: context,
                        barrierColor: ColorConsts.kBackgroundColor,
                        builder: (BuildContext context) {
                          return Dialog(
                            elevation: 50,
                            backgroundColor: Colors.transparent,
                            child: Stack(
                              children: [
                                Container(
                                  width: MediaQuery.of(context).size.width,
                                  decoration: BoxDecoration(
                                    color: Colors.transparent,
                                    shape: BoxShape.rectangle,
                                    borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(10),
                                        topRight: Radius.circular(10)),
                                    image: DecorationImage(
                                      image: NetworkImage(
                                          bookingItem.coverImage ?? ''),
                                      fit: BoxFit.fitWidth,
                                      onError: (exception, stackTrace) {
                                        //retr
                                      },
                                      opacity: 0.9,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: IconButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    icon: const Icon(
                                      Icons.close,
                                      color: ColorConsts.kBodyTextColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        });
                  },
                  child: Container(
                    height: 280,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      shape: BoxShape.rectangle,
                      borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(10),
                          topRight: Radius.circular(10)),
                      image: DecorationImage(
                        image: NetworkImage(bookingItem.coverImage ?? ''),
                        fit: BoxFit.cover,
                        onError: (exception, stackTrace) {
                          //retr
                        },
                        opacity: 0.9,
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.only(
                      left: 20, right: 20, top: 30, bottom: 10),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(bookingItem.name ?? '',
                            style: PackageViewStyles.packageHeadingStyle()),
                        const SizedBox(
                          height: 30,
                        ),
                        Text('Package Details',
                            style: PackageViewStyles.packageSubHeadingStyle()),
                        const SizedBox(
                          height: AlignmentConstants.spaceBetweenCards,
                        ),
                        Text(bookingItem?.description ?? "",
                            style: PackageViewStyles.packageBodyStyle()),
                        const SizedBox(
                          height: AlignmentConstants.spaceBetweenCards,
                        ),
                        Text('Category',
                            style: PackageViewStyles.packageSubHeadingStyle()),
                        const SizedBox(
                          height: AlignmentConstants.spaceBetweenCards,
                        ),
                        Text(bookingItem?.catagoryId!.name! ?? "",
                            style: PackageViewStyles.packageBodyStyle()),
                        const SizedBox(
                          height: AlignmentConstants.spaceBetweenCards,
                        ),
                        Text('Price',
                            style: PackageViewStyles.packageSubHeadingStyle()),
                        const SizedBox(
                          height: AlignmentConstants.spaceBetweenCards,
                        ),
                        Text(bookingItem?.price ?? "",
                            style: PackageViewStyles.packageBodyStyle()),
                        const SizedBox(
                          height: AlignmentConstants.spaceBetweenCards,
                        ),
                        Text('Duration',
                            style: PackageViewStyles.packageSubHeadingStyle()),
                        const SizedBox(
                          height: AlignmentConstants.spaceBetweenCards,
                        ),
                        Text("${bookingItem!.time} Hours" ?? "",
                            style: PackageViewStyles.packageBodyStyle()),
                        const SizedBox(
                          height: AlignmentConstants.spaceBetweenCards,
                        ),
                      ]),
                ),
              ],
            ),

            //close button
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.close,
                  color: ColorConsts.kBodyTextColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
