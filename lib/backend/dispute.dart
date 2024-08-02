class BookingDsipute {
  int? id;
  int? booking;
  String? reason;
  String? status;
  int? user;
  DateTime? created;
  DateTime? updated;

  BookingDsipute({
    this.id,
    this.booking,
    this.reason,
    this.status,
    this.user,
    this.created,
    this.updated,
  });

  factory BookingDsipute.fromJson(Map<String, dynamic> json) {
    return BookingDsipute(
      id: json['id'],
      booking: json['booking'],
      reason: json['reason'],
      status: json['status'],
      user: json['user'],
      created: DateTime.parse(json['created']),
      updated: DateTime.parse(json['updated']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'booking': booking,
      'reason': reason,
      'status': status,
      'user': user,
    };
  }
}
