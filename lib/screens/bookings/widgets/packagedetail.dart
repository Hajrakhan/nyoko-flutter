import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/photogapherProfile.dart';

class PackageDetails extends StatelessWidget {
  final BookingItem bookingItem;
  const PackageDetails({super.key, required this.bookingItem});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
            child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //cover image
            GestureDetector(
              onTap: () {
                //show image in full screen using hero animation in a dialog
                showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return Dialog(
                        elevation: 50,
                        backgroundColor: Colors.transparent,
                        child: Stack(
                          children: [
                            Container(
                              height: MediaQuery.of(context).size.height * 0.8,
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
                                  fit: BoxFit.cover,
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
                                  color: kTextColor,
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
              padding: const EdgeInsets.all(8.0),
              child: Text(
                bookingItem.name ?? '',
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: kTextColor),
              ),
            ),
            //category and price
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Catagory: ${bookingItem.catagoryId!.name}',
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: kTextColor),
                  ),
                  Text(
                    bookingItem.price ?? '',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: kTextColor),
                  ),
                ],
              ),
            ),
            //devider
            const Divider(
              color: kAccentColor,
              thickness: 1,
            ),
            //description
            Container(
              padding: const EdgeInsets.all(8.0),
              height: 200,
              child: Markdown(
                data: bookingItem.description ?? '',
                styleSheet: MarkdownStyleSheet(
                  p: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: kTextColor),
                  strong: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: kTextColor),
                ),
              ),
            ),
            //devider
            const Divider(
              color: kAccentColor,
              thickness: 1,
            ),
            //package details eg number of photos, duration etc
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text(
                'Package Details',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: kTextColor),
              ),
            ),
            //devider
            const Divider(
              color: kAccentColor,
              thickness: 1,
            ),
            //package details eg number of photos, duration etc in bullet points
            Container(
              padding: const EdgeInsets.all(8.0),
              height: 50,
              child: Markdown(
                data: 'Duration: ${bookingItem.time} hours',
                styleSheet: MarkdownStyleSheet(
                  p: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: kTextColor),
                  strong: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: kTextColor),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8.0),
              height: 50,
              child: Markdown(
                data: 'Number of Photos: ${bookingItem.photos}',
                styleSheet: MarkdownStyleSheet(
                  p: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: kTextColor),
                  strong: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: kTextColor),
                ),
              ),
            ),
          ],
        )),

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
              color: kTextColor,
            ),
          ),
        ),
      ],
    );
  }
}
