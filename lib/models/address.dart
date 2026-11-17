class CustomerAddress {
  const CustomerAddress({
    this.id,
    required this.label,
    required this.addressLine,
    required this.city,
    required this.latitude,
    required this.longitude,
    this.landmark,
    this.pincode,
    this.isDefault = false,
  });
  final int? id;
  final String label, addressLine, city;
  final double latitude, longitude;
  final String? landmark, pincode;
  final bool isDefault;

  factory CustomerAddress.fromJson(Map<String, dynamic> json) =>
      CustomerAddress(
        id: (json['id'] as num?)?.toInt(),
        label: '${json['label'] ?? ''}',
        addressLine: '${json['address_line'] ?? ''}',
        city: '${json['city'] ?? ''}',
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
        landmark: json['landmark']?.toString(),
        pincode: json['pincode']?.toString(),
        isDefault: json['is_default'] == true || json['is_default'] == 1,
      );
  Map<String, dynamic> toJson() => {
    'label': label,
    'address_line': addressLine,
    'city': city,
    'latitude': latitude,
    'longitude': longitude,
    if (landmark != null) 'landmark': landmark,
    if (pincode != null) 'pincode': pincode,
    'is_default': isDefault,
  };
}
