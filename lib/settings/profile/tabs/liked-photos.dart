// import 'package:flutter/material.dart';
// import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
// import 'package:get/get.dart';
// import 'package:nyoko/Utils/consts/alignment_consts.dart';
// import 'package:nyoko/Utils/consts/app_styles.dart';
// import 'package:nyoko/Utils/text_consts/app_strings.dart';
// import 'package:nyoko/Utils/consts/color_consts.dart';
// import 'package:nyoko/Utils/widgets/show-images.dart';
// import 'package:nyoko/homescreen/controller/home_controller.dart';
// import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
// import 'package:nyoko/settings/profile/controller/porfolio_controller.dart';
// import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
// import 'package:nyoko/settings/profile/widgets/portfolio_upload_btton.dart';

// class LikedPhotos extends StatelessWidget {
//   LikedPhotos({super.key, this.isWeb});
//   bool? isWeb;
//   HomeController homeController = Get.find();

//   @override
//   Widget build(BuildContext context) {
//     return 
    
//     Scaffold(
//       body: FutureBuilder(
//         future: homeController.getBookMarkedImages(),
//         builder: (context, snapshot) {
//           return MasonryGridView.builder(
//             shrinkWrap: true,
//             physics: NeverScrollableScrollPhysics(),
//             gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: isWeb! ? 3 : 2, // Number of columns
//             ),
//             itemCount: portfolioController.portfolio.length + 1,
//             mainAxisSpacing: 10, // Vertical spacing
//             crossAxisSpacing: 10, // Horizontal spacing
//             itemBuilder: (context, index) {
//               if (index == 0) {
//                 if (portfolioController.portfolio.length >= 30) {
//                   return Container(
//                     width: double.infinity,
//                     decoration: BoxDecoration(
//                       color: ColorConsts.kCardsColor,
//                       borderRadius: BorderRadius.circular(
//                           AlignmentConstants.borderRadius),
//                       //dash border
//                       border: Border.all(
//                           color: ColorConsts.kCardsColor,
//                           width: 2,
//                           style: BorderStyle.solid),
//                     ),
//                     child: const Center(
//                       child: Text(
//                         'You can upload only 30 photos on your portfolio.',
//                         textAlign: TextAlign.center,
//                         style: TextStyle(
//                           color: ColorConsts.kBodyTextColor,
//                           fontSize: 12,
//                           fontFamily: kFontFamily,
//                         ),
//                       ),
//                     ),
//                   );
//                 }
//                 return GestureDetector(
//                     onTap: () async {
//                       portfolioController.uploadPortfolio(
//                         context,
//                       );
//                     },
//                     child: potfolioButton2());
//               }
//               return ImageView(isWeb: isWeb!, index: index);
//             },
//           ),
//         );
//       },
//     );
//   }
// }

// class ImageView extends StatefulWidget {
//   ImageView({super.key, required this.isWeb, required this.index});
//   bool isWeb;
//   int index;
//   @override
//   State<ImageView> createState() => _ImageViewState();
// }

// class _ImageViewState extends State<ImageView> {
//   PortfolioController portfolioController = Get.find();
//   bool isSelected = false;
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onLongPress: () {
//         setState(() {
//           isSelected = !isSelected;
//         });
//       },
//       onTap: () {
//         if (widget.isWeb) {
//           showImages(context, widget.index - 1, portfolioController.portfolio);
//         } else {
//           Navigator.of(context).push(MaterialPageRoute(
//               builder: (context) => PhotographerPortfolioImageView(
//                     currentIndex: widget.index - 1,
//                     images: portfolioController.portfolio,
//                   )));
//         }
//       },
//       child: Stack(
//         children: [
//           ClipRRect(
//             borderRadius:
//                 BorderRadius.circular(AlignmentConstants.borderRadius),
//             child: Image.network(
//               portfolioController.portfolio[widget.index - 1].file!,
//               fit: BoxFit.contain,
//             ),
//           ),
//           if (isSelected == true)
//             Positioned(
//                 top: 10,
//                 right: 10,
//                 child: Container(
//                   height: 45,
//                   width: 45,
//                   decoration: BoxDecoration(
//                     color: const Color.fromARGB(66, 255, 255, 255),
//                     borderRadius: BorderRadius.circular(50),
//                   ),
//                   child: IconButton(
//                     icon: const Icon(Icons.delete_outline),
//                     color: Colors.white,
//                     onPressed: () => {
//                       // setState(() {
//                       //   is_loading = true;
//                       // }),
//                       portfolioController
//                           .deletePortfolio(
//                               portfolioController
//                                   .portfolio[widget.index - 1].id!,
//                               context)
//                           .then((value) => {
//                                 setState(() {
//                                   //   is_loading = false;
//                                   //   is_selected = false;
//                                 }),
//                               })
//                     },
//                   ),
//                 )),
//         ],
//       ),
//     );
//   }
// }
