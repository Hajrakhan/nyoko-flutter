class LoginModel {
  String email;
  String password;
  String error;
  String token;
  String refreshToken;
  LoginModel({
    this.email = '',
    this.password = '',
    this.error = '',
    this.token = '',
    this.refreshToken = '',
  });

  bool get isValid {
    return email.isNotEmpty && password.isNotEmpty;
  }

  bool get hasError {
    return error.isNotEmpty;
  }

  void reset() {
    email = '';
    password = '';
    error = '';
  }

  void setError(String error) {
    this.error = error;
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }

  factory LoginModel.fromJson(Map<String, dynamic> json) {
    return LoginModel(token: json['access'], refreshToken: json['refresh']);
  }

  @override
  String toString() {
    return 'LoginModel(token: $token, refreshToken: $refreshToken)';
  }
}

class TokenData {
  String? tokenType;
  int? userId;
  bool? isStaff;
  int? exp;
  String? email;

  TokenData({this.exp, this.tokenType, this.userId, this.isStaff, this.email});

  TokenData.fromJson(Map<String, dynamic> json) {
    tokenType = json['token_type'];
    userId = json['user_id'];
    isStaff = json['is_staff'];
    exp = json['exp'];

    email = json["email"];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    return data;
  }
}
