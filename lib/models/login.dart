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
    return LoginModel(
      token: json['access'],
      refreshToken: json['refresh'],
    );
  }

  @override
  String toString() {
    return 'LoginModel(token: $token, refreshToken: $refreshToken)';
  }
}
