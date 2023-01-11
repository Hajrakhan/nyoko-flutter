import 'package:nyoko/models/contactus.dart';
import 'package:nyoko/models/feedback.dart';
import 'package:nyoko/models/invite.dart';
import 'package:nyoko/utils/api.dart';

class CommonFunctinalities {
  static Future<int> contactUs(ContactUsModel contactUsModel) async {
    final response = await ApiWrapper.post(
      '/contact_us/',
      isauthenticated: false,
      body: contactUsModel.toMap(),
    );
    return response.statusCode;
  }

  static Future<int> sendFeedback(FeedbackModel feedbackModel) async {
    final response = await ApiWrapper.post(
      '/get_feedback/',
      isauthenticated: false,
      body: feedbackModel.toMap(),
    );
    print(feedbackModel.toMap());
    return response.statusCode;
  }

  static Future<int> sendInvite(InviteModel inviteModel) async {
    final response = await ApiWrapper.post(
      '/post_invite/',
      isauthenticated: false,
      body: inviteModel.toMap(),
    );
    return response.statusCode;
  }
}
