class User {
  final String id;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? address;
  final String? imageUrl;
  final bool? isActive;
  final String? username;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.address,
    this.imageUrl,
    this.isActive,
    this.username,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    String? address,
    String? imageUrl,
    bool? isActive,
    String? username,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      username: username ?? this.username,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'address': address,
      'imageUrl': imageUrl,
      'isActive': isActive,
      'username': username,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phoneNumber'],
      address: json['address'],
      imageUrl: json['imageUrl'],
      isActive: json['isActive'] is bool ? json['isActive'] : (json['isActive'] == 1 || json['isActive'] == true),
      username: json['username'],
    );
  }
}
