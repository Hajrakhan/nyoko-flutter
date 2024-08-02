class SignupModel {
  String email;
  String password;
  String fullName;
  String username;
  bool privacyPolicy;
  String error;

  SignupModel({
    this.email = '',
    this.password = '',
    this.fullName = '',
    this.username = '',
    this.privacyPolicy = false,
    this.error = '',
  });

  bool get isValid {
    return email.isNotEmpty &&
        password.isNotEmpty &&
        username.isNotEmpty &&
        fullName.isNotEmpty &&
        privacyPolicy;
  }

  bool get hasError {
    return error.isNotEmpty;
  }

  void reset() {
    email = '';
    password = '';
    fullName = '';
    privacyPolicy = false;
    error = '';
  }

  void setError(String error) {
    this.error = error;
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'fullName': fullName,
      'username': username,
      'privacyPolicy': privacyPolicy,
    };
  }

  factory SignupModel.fromJson(Map<String, dynamic> json) {
    return SignupModel(
      email: json['email'],
      password: json['password'],
      fullName: json['fullName'],
      username: json['username'],
    );
  }

  @override
  String toString() {
    return 'SignupModel{email: $email, password: $password,fullName: $fullName, username: $username}';
  }
}
