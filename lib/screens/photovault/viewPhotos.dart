import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/screens/photovault/viewPicture.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:provider/provider.dart';

class ViewPhotosScreen extends StatefulWidget {
  static const routeName = 'view-photos-screen';
  const ViewPhotosScreen({
    super.key,
  });

  @override
  State<ViewPhotosScreen> createState() => _ViewPhotosScreenState();
}

class _ViewPhotosScreenState extends State<ViewPhotosScreen>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return Text('Hello worls');
    // return FlutterEasyLoading(
    //   child: Scaffold(
    //       appBar: AppBar(
    //         title: const Text('View Photos'),
    //         centerTitle: false,
    //         // leading: backButton(context),
    //       ),
    //       body: Container(
    //           padding: const EdgeInsets.only(
    //             top: 20,
    //             left: AlignmentConstants.horizontalPadding,
    //             right: AlignmentConstants.horizontalPadding,
    //           ),
    //           color: ColorConsts.kBackgroundColor,
    //           child: Consumer<PhotoVaultP>(
    //               builder: (context, PhotoVaultP photovault, child) {
    //             return SingleChildScrollView(
    //               child: Column(
    //                 children: [
    //                   Text('${photovault.files.length} Images total'),
    //                   const SizedBox(
    //                     height: 30,
    //                   ),
    //                   GridView.builder(
    //                     physics: const NeverScrollableScrollPhysics(),
    //                     itemCount: photovault.files.length,
    //                     shrinkWrap: true,
    //                     gridDelegate: //auto increase the main axis count
    //                         const SliverGridDelegateWithMaxCrossAxisExtent(
    //                       maxCrossAxisExtent: 300,
    //                       childAspectRatio: 1 / 1,
    //                       crossAxisSpacing: 20,
    //                       mainAxisSpacing: 20,
    //                     ),
    //                     itemBuilder: (context, index) {
    //                       return GestureDetector(
    //                         onTap: (() => GoRouter.of(context).push(
    //                                 '/${ViewPictureScreen.routeName}',
    //                                 extra: {
    //                                   "url": photovault.files[index],
    //                                   "fromFile": false,
    //                                 })),
    //                         child: CachedNetworkImage(
    //                           imageUrl: photovault.files[index],
    //                           height: 100,
    //                           width: 100,
    //                         ),
    //                       );
    //                     },
    //                   )
    //                 ],
    //               ),
    //             );
    //           }))),
    // );
  }
}
