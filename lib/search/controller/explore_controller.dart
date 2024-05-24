import 'dart:math';

import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/search/photogrpaher_profile.dart/photographer.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

class ExploreController extends GetxController {
  RxString currentImage = 'assets/explore/${Random().nextInt(19) + 1}.png'.obs;

  onVerticalDrag() {
    currentImage.value = 'assets/explore/${Random().nextInt(19) + 1}.png';
  }

  onSugestionSelected(suggestion, context) {
    PersistentNavBarNavigator.pushNewScreen(context,
        screen: PhotographerProfile(id: suggestion.id));
  }

  //get searched photographers bu username retern usermodel list
  Future<List<UserModel>> getPhotographerByUsername(String search) async {
    List<UserModel> searched =
        await SearchData().searchPhotographerUsername(search);
    return searched;
  }
}
