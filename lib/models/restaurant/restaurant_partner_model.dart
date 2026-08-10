class RestaurantPartner {
  final String id;
  final String name;
  final String email;
  final String phone;
  final bool isApproved;
  final String? address;
  final String? imageUrl;
  final double? lat;
  final double? lng;

  RestaurantPartner({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.isApproved = false,
    this.address,
    this.imageUrl,
    this.lat,
    this.lng,
  });

  factory RestaurantPartner.fromMap(Map<String, dynamic> map) {
    return RestaurantPartner(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      isApproved: map['isApproved'] ?? false,
      address: map['address'],
      imageUrl: map['imageUrl'],
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'isApproved': isApproved,
      'address': address,
      'imageUrl': imageUrl,
      'lat': lat,
      'lng': lng,
    };
  }

  RestaurantPartner copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    bool? isApproved,
    String? address,
    String? imageUrl,
    double? lat,
    double? lng,
  }) {
    return RestaurantPartner(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      isApproved: isApproved ?? this.isApproved,
      address: address ?? this.address,
      imageUrl: imageUrl ?? this.imageUrl,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }
}