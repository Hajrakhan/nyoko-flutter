import 'package:qap/models/contactus.dart';
import 'package:qap/models/feedback.dart';
import 'package:qap/models/invite.dart';
import 'package:qap/Utils/functions/api.dart';

class CommonFunctinalities {
  static Future<int> contactUs(ContactUsModel contactUsModel) async {
    try {
      final response = await ApiWrapper.post(
        '/contact_us/',
        isauthenticated: false,
        body: contactUsModel.toMap(),
      );
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> sendFeedback(FeedbackModel feedbackModel) async {
    try {
      final response = await ApiWrapper.post(
        '/get_feedback/',
        isauthenticated: false,
        body: feedbackModel.toMap(),
      );
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> sendInvite(InviteModel inviteModel) async {
    try {
      final response = await ApiWrapper.post(
        '/post_invite/',
        isauthenticated: true,
        body: inviteModel.toMap(),
      );
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }
}
