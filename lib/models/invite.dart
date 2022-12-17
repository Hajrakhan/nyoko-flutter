class InviteModel {
  final String email;

  InviteModel({required this.email});

  Map<String, dynamic> toMap() {
    return {
      'email': email,
    };
  }

  factory InviteModel.fromMap(Map<String, dynamic> map) {
    return InviteModel(
      email: map['email'],
    );
  }
}
