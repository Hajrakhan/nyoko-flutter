import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/widgets/show-images.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:nyoko/settings/profile/controller/porfolio_controller.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/settings/profile/widgets/portfolio_upload_btton.dart';

class LikedPhotos extends StatelessWidget {
  LikedPhotos({super.key, this.isWeb});
  bool? isWeb;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
            padding: const EdgeInsets.only(
                top: AlignmentConstants.topPadding,
                left: AlignmentConstants.horizontalPadding,
                right: AlignmentConstants.horizontalPadding),
            child: SingleChildScrollView(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  ReusedWidgets.topBar(title: "Saved Photos"),
                  FutureBuilder(
                    future: UserData().getBookmarkImages(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      }
                      return MasonryGridView.builder(
                        shrinkWrap: true,
                        gridDelegate:
                            SliverSimpleGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, // Number of columns
                        ),
                        itemCount: snapshot.data!.results!.length,
                        mainAxisSpacing: 10, // Vertical spacing
                        crossAxisSpacing: 10, // Horizontal spacing
                        itemBuilder: (context, index) {
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    AlignmentConstants.borderRadius),
                                child: Image.network(
                                  snapshot.data!.results![index].picture!.file!,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              Positioned(
                                  top: 10,
                                  right: 10,
                                  child: InkWell(
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      child: Icon(
                                        Icons.favorite,
                                        color: ColorConsts.kHighlightColor,
                                        size: 22,
                                      ),
                                    ),
                                    onTap: () {
                                      print(snapshot
                                          .data!.results![index].picture!.id!);
                                      PhotovaultBackend().bookmarkPicture(
                                          snapshot.data!.results![index]
                                              .picture!.id!);

                                      snapshot.data!.results!.removeAt(index);
                                      print(snapshot.data!.results!.length);
                                    },
                                  ))
                            ],
                          );
                        },
                      );
                    },
                  )
                ]))));
  }
}

class ImageView extends StatefulWidget {
  ImageView({super.key, required this.isWeb, required this.index});
  bool isWeb;
  int index;
  @override
  State<ImageView> createState() => _ImageViewState();
}

class _ImageViewState extends State<ImageView> {
  PortfolioController portfolioController = Get.find();
  bool isSelected = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () {
        setState(() {
          isSelected = !isSelected;
        });
      },
      onTap: () {
        if (widget.isWeb) {
          showImages(context, widget.index - 1, portfolioController.portfolio);
        } else {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => PhotographerPortfolioImageView(
                    currentIndex: widget.index - 1,
                    images: portfolioController.portfolio,
                  )));
        }
      },
      child: Stack(
        children: [
          ClipRRect(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
            child: Image.network(
              portfolioController.portfolio[widget.index - 1].file!,
              fit: BoxFit.contain,
            ),
          ),
          if (isSelected == true)
            Positioned(
                top: 10,
                right: 10,
                child: Container(
                  height: 45,
                  width: 45,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(66, 255, 255, 255),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    color: Colors.white,
                    onPressed: () => {
                      // setState(() {
                      //   is_loading = true;
                      // }),
                      portfolioController
                          .deletePortfolio(
                              portfolioController
                                  .portfolio[widget.index - 1].id!,
                              context)
                          .then((value) => {
                                setState(() {
                                  //   is_loading = false;
                                  //   is_selected = false;
                                }),
                              })
                    },
                  ),
                )),
        ],
      ),
    );
  }
}
