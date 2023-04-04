import 'package:flutter/material.dart';
import 'package:nyoko/screens/photovault/viewPicture.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

Widget FileShowWidget(String url, BuildContext context) {
  String filename = url.split('/').last;
  if (filename.contains('?')) {
    filename = filename.split('?').first;
  }
  String fileType = filename.split('.').last;
  //remove ?raw=1 from the end of filetypes if they exist
  if (fileType.contains('?')) {
    fileType = fileType.split('?').first;
  }
  bool isImage = false;
  if (fileType == 'jpg' ||
      fileType == 'jpeg' ||
      fileType == 'png' ||
      fileType == 'gif') {
    isImage = true;
  }

  return Container(
    padding: const EdgeInsets.all(10),
    child: Column(
      children: [
        isImage
            ? GestureDetector(
                onTap: (() => PersistentNavBarNavigator.pushNewScreen(context,
                    withNavBar: false,
                    screen: ViewPictureScreen(
                      url: url,
                    ))),
                child: Image.network(
                  url,
                  height: 100,
                  width: 100,
                ),
              )
            : GestureDetector(
                onLongPress: () {
                  //show menu options
                },
                onTap: () {
                  //show the popup which says you can't view this file it can be viewed after downloading
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'You can\'t view this file, you can download it and view it later'),
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
                child: Container(
                  height: 100,
                  width: 100,
                  color: Colors.grey,
                  child: Center(
                    child: Text(
                      fileType,
                      style: Theme.of(context).textTheme.bodyText1,
                    ),
                  ),
                ),
              ),
        const SizedBox(
          height: 10,
        ),
        Text(
          '$filename',
          style: Theme.of(context).textTheme.bodyText1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}
