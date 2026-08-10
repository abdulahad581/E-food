class AdminModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final List<String> permissions;
  final bool isActive;
  final String createdAt;
  final String? lastLogin;

  AdminModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.permissions = const [],
    this.isActive = true,
    required this.createdAt,
    this.lastLogin,
  });

  factory AdminModel.fromMap(Map<String, dynamic> map) {
    return AdminModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      permissions: List<String>.from(map['permissions'] ?? []),
      isActive: map['isActive'] ?? true,
      createdAt: map['createdAt'] ?? DateTime.now().toIso8601String(),
      lastLogin: map['lastLogin'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'permissions': permissions,
      'isActive': isActive,
      'createdAt': createdAt,
      'lastLogin': lastLogin,
    };
  }

  AdminModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    List<String>? permissions,
    bool? isActive,
    String? createdAt,
    String? lastLogin,
  }) {
    return AdminModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      permissions: permissions ?? this.permissions,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }
}