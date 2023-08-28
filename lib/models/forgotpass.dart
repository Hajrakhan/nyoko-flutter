class ForgotPassModel {
  String email;

  ForgotPassModel({
    required this.email,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['email'] = email;
    return data;
  }
}

class ResetPassModel {
  String uid;
  String token;
  String password;
  String confirmPassword;

  ResetPassModel({
    required this.uid,
    required this.token,
    required this.password,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['uid'] = uid;
    data['token'] = token;
    data['password'] = password;
    data['confirm_password'] = confirmPassword;
    return data;
  }

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['uid'] = uid;
    data['token'] = token;
    data['password'] = password;
    data['confirm_password'] = confirmPassword;
    return data;
  }
}
