class CustomerUser {
  const CustomerUser({
    required this.id,
    required this.phone,
    this.name,
    this.email,
  });

  final int id;
  final String phone;
  final String? name;
  final String? email;

  bool get needsProfile => name == null || name!.trim().isEmpty;

  factory CustomerUser.fromJson(Map<String, dynamic> json) => CustomerUser(
    id: (json['id'] as num?)?.toInt() ?? 0,
    phone: json['phone']?.toString() ?? '',
    name: json['name']?.toString(),
    email: json['email']?.toString(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'phone': phone,
    'name': name,
    'email': email,
  };
}
