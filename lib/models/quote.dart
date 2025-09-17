class CreateQuoteModel {
  //required
  final int? category;
  final String customerEmail;
  //optional
  final String? phoneNumber;
  final String? startDate;
  final String? endDate;
  final String? about;
  final String? location;
  final String? lat;
  final String? lng;
  final String? price;
  final int? funnelPackage;
  final int? mapLocation;
  final String? description;
  bool? isBusiness;

  CreateQuoteModel(
      {this.category,
      required this.customerEmail,
      this.phoneNumber,
      this.startDate,
      this.endDate,
      this.about,
      this.location,
      this.lat,
      this.lng,
      this.price,
      this.funnelPackage,
      this.isBusiness,
      this.mapLocation,
      this.description});

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'description': description,
      'customer_email': customerEmail,
      'phone_number': phoneNumber,
      'start_date': startDate,
      'end_date': endDate,
      'about': about,
      'location': location,
      'lat': lat,
      'lng': lng,
      'price': price,
      'funnel_package': funnelPackage,
      'map_location': mapLocation
    };
  }
}
