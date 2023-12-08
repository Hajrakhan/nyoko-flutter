// import 'package:flutter/material.dart';
// import 'package:nyoko/Utils/consts/color_consts.dart';
// import 'package:nyoko/Utils/consts/consts.dart';
// import 'package:nyoko/providers/photovault.dart';
// import 'package:nyoko/providers/profile_p.dart';
// import 'package:nyoko/screens/photovault/files.dart';
// import 'package:nyoko/screens/photovault/widgets/folder.dart';
// import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
// import 'package:provider/provider.dart';

// class FoldersScreen extends StatefulWidget {
//   static const routeName = 'photovault';
//   const FoldersScreen({super.key});

//   @override
//   State<FoldersScreen> createState() => _FoldersScreenState();
// }

// class _FoldersScreenState extends State<FoldersScreen> {
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     Provider.of<PhotoVaultP>(context, listen: false).getDeliverables();
//   }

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
//           children: [
//             Consumer<PhotoVaultP>(
//               builder: (context, photovault, child) {
//                 //topbar with count and layout
//                 return SizedBox(
//                   height: 50,
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'Folders',
//                         style: Theme.of(context).textTheme.titleLarge,
//                       ),
//                       Row(
//                         children: [
//                           const SizedBox(
//                             width: 10,
//                           ),
//                           IconButton(
//                             focusColor: ColorConsts.kHeadingsAndLogosColor,
//                             onPressed: () {},
//                             icon: const Icon(Icons.grid_view,
//                                 color: ColorConsts.kHeadingsAndLogosColor),
//                           ),
//                           IconButton(
//                             focusColor: ColorConsts.kHeadingsAndLogosColor,
//                             onPressed: () {},
//                             icon: const Icon(Icons.list,
//                                 color: ColorConsts.kHeadingsAndLogosColor),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//             const SizedBox(
//               height: 20,
//             ),
//             Consumer<PhotoVaultP>(
//               builder: (context, PhotoVaultP photovault, child) {
//                 return Expanded(
//                   child: GridView.builder(
//                     gridDelegate:
//                         const SliverGridDelegateWithFixedCrossAxisCount(
//                       crossAxisCount: 2,
//                       crossAxisSpacing: 20,
//                       mainAxisSpacing: 20,
//                     ),
//                     itemCount: photovault.deliverables.length,
//                     itemBuilder: (context, index) {
//                       return GestureDetector(
//                         onTap: () {
//                           // Navigator.of(context).pushNamed(
//                           //   '/photovault/files',
//                           //   arguments: photovault.deliverables[index].folder,
//                           // );
//                           PersistentNavBarNavigator.pushNewScreen(context,
//                               withNavBar: true,
//                               screen: FilesScreen(
//                                   folderName:
//                                       photovault.deliverables[index].folder ??
//                                           ''));
//                         },
//                         child: FolderWidget(
//                           deliverable: photovault.deliverables[index],
//                           isPhotographer: isPhotographer,
//                         ),
//                       );
//                     },
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
