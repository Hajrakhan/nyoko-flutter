// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:nyoko/Utils/consts/color_consts.dart';
// import 'package:nyoko/Utils/consts/consts.dart';
// import 'package:nyoko/providers/photovault.dart';
// import 'package:nyoko/providers/profile_p.dart';
// import 'package:nyoko/screens/photovault/upload.dart';
// import 'package:nyoko/screens/photovault/upload.dart';
// import 'package:nyoko/screens/photovault/widgets/file.dart';
// import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
// import 'package:provider/provider.dart';
// import 'package:shimmer/shimmer.dart';

// class FilesScreen extends StatefulWidget {
//   static const routeName = 'photovault/files';
//   final String folderName;
//   const FilesScreen({super.key, required this.folderName});

//   @override
//   State<FilesScreen> createState() => _FilesScreenState();
// }

// class _FilesScreenState extends State<FilesScreen> {
//   int totalFiles = 0;
//   int uploadedFiles = 0;
//   @override
//   Widget build(BuildContext context) {
//     bool isPhotographer =
//         Provider.of<ProfileP>(context).isVerifiedPhotographer();
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Booking Manager'),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 20),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.start,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const SizedBox(
//               height: 20,
//             ),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Consumer<PhotoVaultP>(
//                   builder: (context, PhotoVaultP photovault, child) {
//                     return Text(
//                       '${photovault.deliverables.where((element) => element.folder == widget.folderName).first.totalFiles} ${photovault.deliverables.where((element) => element.folder == widget.folderName).first.totalFiles == 1 ? 'file' : 'files'}',
//                       style: Theme.of(context).textTheme.titleLarge,
//                     );
//                   },
//                 ),
//                 Row(
//                   children: [
//                     const SizedBox(
//                       width: 10,
//                     ),
//                     isPhotographer
//                         ? IconButton(
//                             focusColor: ColorConsts.kHeadingsAndLogosColor,
//                             onPressed: () => {
//                               // PersistentNavBarNavigator.pushNewScreen(context,
//                               //     screen: UploadManagerScreen(
//                               //         bookingId: int.parse(
//                               //             widget.folderName.split('/')[1])),
//                               //     withNavBar: true)
//                             },
//                             icon: const Icon(Icons.add_a_photo_rounded,
//                                 color: ColorConsts.kHeadingsAndLogosColor),
//                           )
//                         : const SizedBox(),
//                     IconButton(
//                       focusColor: ColorConsts.kHeadingsAndLogosColor,
//                       onPressed: () {},
//                       icon: const Icon(Icons.list,
//                           color: ColorConsts.kHeadingsAndLogosColor),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             const SizedBox(
//               height: 20,
//             ),
//             Consumer<PhotoVaultP>(
//               builder: (context, PhotoVaultP photovault, child) {
//                 return FutureBuilder(
//                   future: photovault.getFiles(photovault.deliverables
//                       .where((element) => element.folder == widget.folderName)
//                       .first),
//                   builder: (context, snapshot) =>
//                       snapshot.connectionState == ConnectionState.waiting
//                           ? Expanded(
//                               child: Container(
//                                 margin: const EdgeInsets.all(10),
//                                 child: Shimmer.fromColors(
//                                   baseColor: Colors.black12,
//                                   highlightColor: Colors.white,
//                                   child: GridView.builder(
//                                     itemCount: 8,
//                                     gridDelegate:
//                                         const SliverGridDelegateWithFixedCrossAxisCount(
//                                       crossAxisCount: 2,
//                                       crossAxisSpacing: 10,
//                                       mainAxisSpacing: 10,
//                                     ),
//                                     itemBuilder: (context, index) {
//                                       return Container(
//                                         padding: const EdgeInsets.all(10),
//                                         height: 100,
//                                         width: 100,
//                                         color: Colors.grey,
//                                       );
//                                     },
//                                   ),
//                                 ),
//                               ),
//                             )
//                           : Expanded(
//                               child: GridView.builder(
//                                 itemCount: snapshot.data?.length,
//                                 gridDelegate:
//                                     const SliverGridDelegateWithFixedCrossAxisCount(
//                                   crossAxisCount: 2,
//                                   crossAxisSpacing: 10,
//                                   mainAxisSpacing: 10,
//                                 ),
//                                 itemBuilder: (context, index) {
//                                   return FileShowWidget(
//                                       url: snapshot.data![index].file!,
//                                       context: context,
//                                       isFile: false);
//                                 },
//                               ),
//                             ),
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
