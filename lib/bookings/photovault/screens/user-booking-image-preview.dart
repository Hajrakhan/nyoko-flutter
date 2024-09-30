import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';

userBookingImagesPreview(
    BuildContext context, int initialIndex, List<String> imageUrls) {
  PageController pageController = PageController(initialPage: initialIndex);

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.only(bottom: 69),
        child: StatefulBuilder(
          builder: (context, setState) {
            return Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  color: Colors.black.withOpacity(0.8),
                  padding: const EdgeInsets.only(bottom: 100, top: 40),
                  child: PageView.builder(
                    controller: pageController,
                    itemCount: imageUrls.length,
                    onPageChanged: (index) {
                      setState(() {
                        initialIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return PhotoView(
                        imageProvider: NetworkImage(imageUrls[initialIndex]),
                        minScale: PhotoViewComputedScale.contained * 0.8,
                        maxScale: PhotoViewComputedScale.covered * 2,
                        enableRotation: true,
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                        child: const CircleAvatar(
                          backgroundColor: Color(0xff3A3B3B),
                          child: Icon(Icons.close, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 50),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 80,
                  child: Text(
                    imageUrls[initialIndex].split('/').last.split('?').first,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 10,
                  right: 10,
                  child: SizedBox(
                    height: 70,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: imageUrls.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              initialIndex = index;
                            });
                          },
                          child: Container(
                            width: 70,
                            margin: const EdgeInsets.only(right: 5),
                            height: 70,
                            decoration: BoxDecoration(
                              border: initialIndex == index
                                  ? Border.all(color: Colors.white, width: 1)
                                  : null,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                imageUrls[index],
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}
