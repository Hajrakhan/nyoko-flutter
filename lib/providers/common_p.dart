import 'package:flutter/material.dart';
import 'package:nyoko/backend/common.dart';
import 'package:nyoko/models/contactus.dart';
import 'package:nyoko/models/feedback.dart';
import 'package:nyoko/models/invite.dart';

class Common_P with ChangeNotifier {
  //save contact us
  Future<int> contactUs(ContactUsModel contactUs) async {
    final response = await CommonFunctinalities.contactUs(contactUs);
    return response;
  }

  //send feedback
  Future<int> sendFeedback(FeedbackModel feedback) async {
    final response = await CommonFunctinalities.sendFeedback(feedback);
    return response;
  }

  //send invite
  Future<int> sendInvite(InviteModel email) async {
    final response = await CommonFunctinalities.sendInvite(email);
    return response;
  }
}
