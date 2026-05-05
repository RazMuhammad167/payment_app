class Address {
  const Address({
    required this.fullName,
    required this.phone,
    required this.email,
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
  });

  final String fullName;
  final String phone;
  final String email;
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String country;

  String get fullAddress => '$street, $city, $state, $zipCode, $country';

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'street': street,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'country': country,
    };
  }

  factory Address.fromMap(Map<String, dynamic> map) {
    return Address(
      fullName: map['fullName']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      street: map['street']?.toString() ?? '',
      city: map['city']?.toString() ?? '',
      state: map['state']?.toString() ?? '',
      zipCode: map['zipCode']?.toString() ?? '',
      country: map['country']?.toString() ?? '',
    );
  }
}
