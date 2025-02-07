import 'package:get/get.dart';
import 'package:nyoko/admin/api-calls.dart';
import 'package:nyoko/admin/model.dart';

class AdminControlller {
  Rx<AprovalRequests> aprovalRequests = AprovalRequests().obs;
  Rx<bool> isLoading = false.obs;
  getApprovalRequest() {
    isLoading.value = true;
    AdminApis().getAProvalRequests().then(
        (value) => {isLoading.value = false, aprovalRequests.value = value});
  }
}
