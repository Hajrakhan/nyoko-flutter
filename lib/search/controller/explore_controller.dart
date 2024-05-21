import 'dart:math';

import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/providers/search.dart';

class ExploreController extends GetxController {
  RxString currentImage = 'assets/explore/${Random().nextInt(19) + 1}.png'.obs;

  onVerticalDrag() {
    currentImage.value = 'assets/explore/${Random().nextInt(19) + 1}.png';
  }

  onSugestionSelected(suggestion, context) {
    GoRouter.of(context).push('/photographer-profile/${suggestion.id!}');
  }

  //get searched photographers bu username retern usermodel list
  Future<List<UserModel>> getPhotographerByUsername(String search) async {
    List<UserModel> searched =
        await SearchData().searchPhotographerUsername(search);
    return searched;
  }
}
