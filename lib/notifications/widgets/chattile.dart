import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:shimmer/shimmer.dart';

class ChatTile {
  Widget web(
      {required String? title,
      required int selectedChat,
      required String? subtitle,
      required bool isSelected,
      required int index,
      required String? time,
      required String? image,
      required bool isSeen,
      required Function onTap,
      context}) {
    return GestureDetector(
        onTap: () => onTap(),
        child: Container(
            margin: const EdgeInsets.only(bottom: 5, top: 5, right: 20),
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 15),
            // decoration: BoxDecoration(
            //   color: selectedChat == index
            //       ? ColorConsts.kCardsColor
            //       : isSeen == false
            //           ? ColorConsts.kCardsColor.withOpacity(0.5)
            //           : Colors.transparent,
            //   borderRadius: BorderRadius.circular(3),
            //   border: Border.all(
            //     color: selectedChat == index
            //         ? ColorConsts.kCardsColor
            //         : ColorConsts.kBodyTextColor,
            //     width: 0.1,
            //   ),
            // ),
            decoration: BoxDecoration(
              color: selectedChat == index
                  ? ColorConsts.kCardsColor
                  : isSeen == false
                      ? ColorConsts.kCardsColor.withOpacity(0.5)
                      : Colors.transparent,

              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
              border: Border.all(
                  color: ColorConsts.kCardsColor,
                  width: 1,
                  style: BorderStyle.solid),
              // color: ColorConsts.kCardsColor,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Image or placeholder
                image == '' || image == null
                    ? const CircleAvatar(
                        radius: 25,
                        backgroundColor: ColorConsts.kCardsColor,
                        child: Icon(
                          Icons.person,
                          color: Colors.black,
                          size: 20,
                        ),
                      )
                    : Container(
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: CachedNetworkImage(
                          imageUrl: image,
                          fit: BoxFit.cover,
                          width: 58, // Increased width
                          height: 58, // Increased height
                          placeholder: (context, url) => Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Container(
                              color: Colors.grey,
                              width: 58,
                              height: 58,
                            ),
                          ),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            fit: FlexFit.loose,
                            child: Text(
                              '${title}'.capitalize ?? '',
                              style: WebStyles.h7bold(),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(time ?? '', style: AppStyles.h10()),
                        ],
                      ),
                      const SizedBox(height: 5),
                      // Subtitle with icons
                      Row(
                        children: [
                          if (subtitle == "Photo")
                            const Padding(
                              padding: EdgeInsets.only(right: 5),
                              child: Icon(
                                Icons.image,
                                color: ColorConsts.kBodyTextColor,
                                size: 15,
                              ),
                            ),
                          if (subtitle == "File")
                            const Padding(
                              padding: EdgeInsets.only(right: 5),
                              child: Icon(
                                Icons.insert_drive_file,
                                color: ColorConsts.kBodyTextColor,
                                size: 15,
                              ),
                            ),
                          if (subtitle == "Location")
                            const Padding(
                              padding: EdgeInsets.only(right: 5),
                              child: Icon(
                                Icons.location_on,
                                color: ColorConsts.kCancelButtonColor,
                                size: 15,
                              ),
                            ),
                          // Subtitle text
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.15,
                            child: Text(
                              subtitle ?? "",
                              softWrap: true,
                              style: isSeen
                                  ? AppStyles.h10()
                                  : AppStyles.h10Bold(),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            )));
  }

  Widget app(
      {required String? title,
      required String? subtitle,
      required String? time,
      required String? image,
      required bool isSeen,
      required Function onTap,
      context}) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        margin: const EdgeInsets.symmetric(
          vertical: 10,
        ),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
        // decoration: BoxDecoration(
        //   color: !isSeen ? ColorConsts.kCardsColor : Colors.transparent,
        //   borderRadius: BorderRadius.circular(3),
        //   border: Border.all(
        //     color:
        //         !isSeen ? ColorConsts.kCardsColor : ColorConsts.kBodyTextColor,
        //     width: 0.1,
        //   ),
        // ),
        decoration: BoxDecoration(
          color: !isSeen ? ColorConsts.kCardsColor : Colors.transparent,

          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
          border: Border.all(
              color: ColorConsts.kCardsColor,
              width: 2,
              style: BorderStyle.solid),
          // color: ColorConsts.kCardsColor,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Image or placeholder
            image == '' || image == null
                ? const CircleAvatar(
                    radius: 30,
                    backgroundColor: ColorConsts.kCardsColor,
                    child: Icon(
                      Icons.person,
                      color: Colors.black,
                      size: 30,
                    ),
                  )
                : Container(
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: CachedNetworkImage(
                      imageUrl: image,
                      fit: BoxFit.cover,
                      width: 68, // Increased width
                      height: 68, // Increased height
                      placeholder: (context, url) => Shimmer.fromColors(
                        baseColor: Colors.grey[300]!,
                        highlightColor: Colors.grey[100]!,
                        child: Container(
                          color: Colors.grey,
                          width: 68,
                          height: 68,
                        ),
                      ),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                    ),
                  ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        fit: FlexFit.loose,
                        child: Text(
                          '${title}'.capitalize ?? '',
                          style: WebStyles.h7bold(),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(time ?? '', style: AppStyles.h10()),
                    ],
                  ),
                  const SizedBox(height: 5),
                  // Subtitle with icons
                  Row(
                    children: [
                      if (subtitle == "Photo")
                        const Padding(
                          padding: EdgeInsets.only(right: 5),
                          child: Icon(
                            Icons.image,
                            color: ColorConsts.kBodyTextColor,
                            size: 15,
                          ),
                        ),
                      if (subtitle == "File")
                        const Padding(
                          padding: EdgeInsets.only(right: 5),
                          child: Icon(
                            Icons.insert_drive_file,
                            color: ColorConsts.kBodyTextColor,
                            size: 15,
                          ),
                        ),
                      if (subtitle == "Location")
                        const Padding(
                          padding: EdgeInsets.only(right: 5),
                          child: Icon(
                            Icons.location_on,
                            color: ColorConsts.kCancelButtonColor,
                            size: 15,
                          ),
                        ),
                      // Subtitle text
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.45,
                        child: Text(
                          subtitle ?? "",
                          softWrap: true,
                          style: isSeen ? AppStyles.h10() : AppStyles.h10Bold(),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return ListTile(
        onTap: () => onTap(),
        selected: isSeen ? false : true,
        selectedTileColor: ColorConsts.kCardsColor.withOpacity(0.2),
        contentPadding: const EdgeInsets.symmetric(
            vertical: AlignmentConstants.spaceBetweenCards, horizontal: 0),
        leading: image == '' || image == null
            ? defaultUserIcon()
            : imageLoader(image, height: 60, width: 60),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              fit: FlexFit.loose,
              child: Text(
                '${title}'.capitalize ?? '',
                style: const TextStyle(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontSize: 18,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Text(
              time ?? '',
              style: TextStyle(
                color: ColorConsts.kBodyTextColor,
                fontSize: 14,
                fontWeight: isSeen ? FontWeight.normal : FontWeight.bold,
              ),
            ),
          ],
        ),
        subtitle: Row(
          children: [
            if (subtitle == "Photo")
              const Padding(
                padding: const EdgeInsets.only(right: 5),
                child: Icon(
                  Icons.image,
                  color: ColorConsts.kBodyTextColor,
                  size: 15,
                ),
              ),
            if (subtitle == "File")
              const Padding(
                padding: const EdgeInsets.only(right: 5),
                child: Icon(
                  Icons.insert_drive_file,
                  color: ColorConsts.kBodyTextColor,
                  size: 15,
                ),
              ),
            if (subtitle == "Location")
              const Padding(
                padding: const EdgeInsets.only(right: 5),
                child: Icon(
                  Icons.location_on,
                  color: ColorConsts.kCancelButtonColor,
                  size: 15,
                ),
              ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.5,
              child: Text(subtitle ?? "",
                  softWrap: true,
                  style: TextStyle(
                    color: ColorConsts.kBodyTextColor,
                    fontSize: 14,
                    fontWeight: isSeen ? FontWeight.normal : FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis),
            )
          ],
        ));
  }
}
