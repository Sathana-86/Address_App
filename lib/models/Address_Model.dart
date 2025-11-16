class Address {
  String id;
  String name;
  String phone;
  String address;
  String city;
  String state;
  String pincode;
  String type;

  Address({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.type,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] ?? "",
      name: json['name'] ?? "",
      phone: json['phone'] ?? "",
      address: json['address'] ?? "",
      city: json['city'] ?? "",
      state: json['state'] ?? "",
      pincode: json['pincode'] ?? "",
      type: json['type'] ?? "",
    );
  }

  // For POST — do NOT send ID
  Map<String, dynamic> toJsonForPost() {
    return {
      'name': name,
      'phone': phone,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
      'type': type,
    };
  }
}
