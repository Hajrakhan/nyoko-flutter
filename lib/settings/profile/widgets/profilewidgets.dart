import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:shimmer/shimmer.dart';

class ProfileWidgets {
  Widget profilePicWeb({required String url}) {
    return Container(
        margin: EdgeInsets.only(right: 25),
        height: 200,
        width: 200,
        child: ClipRRect(
            child: CachedNetworkImage(
          imageUrl: url == '' ? 'https://via.placeholder.com/150' : url,
          imageBuilder: (context, imageProvider) => Container(
            height: 200,
            width: 200,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: imageProvider,
                fit: BoxFit.cover,
                repeat: ImageRepeat.noRepeat,
              ),
              //rounded corners
            ),
          ),
          placeholder: (context, url) => Shimmer.fromColors(
            baseColor: Colors.black,
            highlightColor: Colors.grey,
            child: Container(
              height: 200,
              width: 200,
              decoration: const BoxDecoration(
                color: Colors.white,
              ),
            ),
          ),
          errorWidget: (context, url, error) => const Icon(Icons.error),
        )));
  }

  Widget profilePic({required String url}) {
    return url == ""
        ? defaultUserIcon(size: 45)
        : CachedNetworkImage(
            imageUrl: url == '' ? 'https://via.placeholder.com/150' : url,
            imageBuilder: (context, imageProvider) => Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: imageProvider,
                  fit: BoxFit.cover,
                  repeat: ImageRepeat.noRepeat,
                ),
                //rounded corners
                borderRadius: const BorderRadius.all(Radius.circular(50)),
              ),
            ),
            placeholder: (context, url) => Shimmer.fromColors(
              baseColor: Colors.black,
              highlightColor: Colors.grey,
              child: Container(
                height: 100,
                width: 100,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(50)),
                ),
              ),
            ),
            errorWidget: (context, url, error) => const Icon(Icons.error),
          );
  }

  Widget coverPic({required String url}) {
    return url == ''
        ? Container(
            height: 150,
            width: double.infinity,
            decoration: const BoxDecoration(
              // Rounded corners
              borderRadius: BorderRadius.all(
                Radius.circular(AlignmentConstants
                    .borderRadius), // Use your custom border radius
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.all(
                Radius.circular(AlignmentConstants.borderRadius),
              ),
              child: SvgPicture.asset(
                'assets/icons/appicon.svg', // Replace with your asset path
                fit: BoxFit.cover,
              ),
            ),
          )
        : CachedNetworkImage(
            imageUrl: url,
            imageBuilder: (context, imageProvider) => Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: imageProvider,
                  fit: BoxFit.cover,
                  repeat: ImageRepeat.noRepeat,
                ),
                //rounded corners
                borderRadius: const BorderRadius.all(
                    Radius.circular(AlignmentConstants.borderRadius)),
              ),
            ),
            placeholder: (context, url) => Center(
              child: Shimmer.fromColors(
                baseColor: Colors.black,
                highlightColor: Colors.grey,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(
                        Radius.circular(AlignmentConstants.borderRadius)),
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            errorWidget: (context, url, error) => const Icon(Icons.error),
          );
  }

  Widget coverPicWeb({required String url}) {
    return CachedNetworkImage(
      imageUrl: url == '' ? 'https://via.placeholder.com/150' : url,
      imageBuilder: (context, imageProvider) => Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: imageProvider,
            fit: BoxFit.cover,
            repeat: ImageRepeat.noRepeat,
          ),
          //rounded corners
          borderRadius: const BorderRadius.all(
              Radius.circular(AlignmentConstants.borderRadius)),
        ),
      ),
      placeholder: (context, url) => Center(
        child: Shimmer.fromColors(
          baseColor: Colors.black,
          highlightColor: Colors.grey,
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(
                  Radius.circular(AlignmentConstants.borderRadius)),
              color: Colors.white,
            ),
          ),
        ),
      ),
      errorWidget: (context, url, error) => const Icon(Icons.error),
    );
  }
}
