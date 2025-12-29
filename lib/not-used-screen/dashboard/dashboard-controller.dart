import 'package:get/get.dart';
import 'package:qap/backend/profile.dart';
import 'package:qap/backend/transactions.dart';
import 'package:qap/backend/user.dart';
import 'package:qap/models/checklist.dart';
import 'package:qap/models/dashboard-data.dart';
import 'package:qap/models/topten.dart';

class DashboardController extends GetxController {
  RxBool isLoading = false.obs;
  RxBool toptenLoading = false.obs;
  ChecklistModel? checklist;

  Rx<DashbaordData?> dashbaordData = DashbaordData().obs;
  Rx<TopTenModel> topTenModel = TopTenModel().obs;

  getDashboardData() async {
    isLoading.value = true;

    DashbaordData? value = await Profile.getDashboardData();
    dashbaordData.value = value;
    isLoading.value = false;
  }

  Future<void> getTop10() async {
    toptenLoading.value = true;
    topTenModel.value = await TransactionsBe.getTopTen();
    toptenLoading.value = false;
    topTenModel.refresh();
  }

  Future<void> getChecklist() async {
    isLoading.value = true;
    print(isLoading.value);
    var response = await UserData().getProfileChecklist();
    checklist = ChecklistModel.fromMap(response);
    isLoading.value = false;
  }
}
