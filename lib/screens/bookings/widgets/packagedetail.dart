import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/photogapherProfile.dart';

class PackageDetails extends StatelessWidget {
  final BookingItem bookingItem;
  const PackageDetails({super.key, required this.bookingItem});

  @override
  Widget build(BuildContext context) {
    print('e');
    return SingleChildScrollView(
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
                  height: 200,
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
              //package name
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                child: Text(
                  bookingItem.name ?? '',
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: ColorConsts.kBodyTextColor),
                ),
              ),
              //category and price
              Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 15, right: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.6,
                      height: 50,
                      child: Text(
                        'Category: ${bookingItem.catagoryId!.name} bookingItem.catagoryId!. name}',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: ColorConsts.kBodyTextColor),
                      ),
                    ),
                    Text(
                      bookingItem.price ?? '',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: ColorConsts.kBodyTextColor),
                    ),
                  ],
                ),
              ),
              //devider
              const Divider(
                color: ColorConsts.kCardsColor,
                thickness: 1,
              ),
              //description
              Container(
                height: 180,
                child: Markdown(
                  data: bookingItem.description ?? '',
                  styleSheet: MarkdownStyleSheet(
                    p: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: ColorConsts.kBodyTextColor),
                    strong: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: ColorConsts.kBodyTextColor),
                  ),
                ),
              ),
              //devider
              const Divider(
                color: ColorConsts.kCardsColor,
                thickness: 1,
              ),
              //package details eg number of photos, duration etc
              const Padding(
                padding: EdgeInsets.only(left: 15, right: 15, bottom: 10),
                child: Text(
                  'Package Details',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: ColorConsts.kBodyTextColor),
                ),
              ),
              //package details eg number of photos, duration etc in bullet points

              Padding(
                padding: const EdgeInsets.only(left: 15, right: 15, bottom: 30),
                child: Text(
                  'Duration: ${bookingItem.time} hours',
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: ColorConsts.kBodyTextColor),
                ),
              ),
              bookingItem.photos == ""
                  ? const SizedBox()
                  : Container(
                      padding: const EdgeInsets.all(8.0),
                      height: 50,
                      child: Markdown(
                        data: 'Number of Photos: ${bookingItem.photos}',
                        styleSheet: MarkdownStyleSheet(
                          p: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: ColorConsts.kBodyTextColor),
                          strong: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: ColorConsts.kBodyTextColor),
                        ),
                      ),
                    ),
            ],
          ),

          //close button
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
  }
}
