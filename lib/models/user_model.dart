class UserModel {
  final String uid;
  final String email;
  final String fullName;
  final String phone;
  final List<String> roles; // e.g. ['client'], ['supplier'], or ['client', 'supplier']
  final String activeRole; // 'client' or 'supplier'
  final String municipality; // e.g. 'Metepec', 'Toluca'
  final String postalCode;
  final List<String> preferredEventTypes;
  final String? businessName;
  final String? warehouseAddress;
  final List<String>? coverageZones;
  final int? estimatedInventory;
  final bool isVerifiedSupplier;
  final String? profileImageUrl;

  UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.phone,
    String? role,
    List<String>? roles,
    String? activeRole,
    this.municipality = 'Metepec',
    this.postalCode = '52140',
    this.preferredEventTypes = const [],
    this.businessName,
    this.warehouseAddress,
    this.coverageZones,
    this.estimatedInventory,
    this.isVerifiedSupplier = false,
    this.profileImageUrl,
  })  : roles = roles ?? [role ?? activeRole ?? 'client'],
        activeRole = activeRole ?? role ?? (roles != null && roles.isNotEmpty ? roles.first : 'client');

  bool get isClient => roles.contains('client');
  bool get isSupplier => roles.contains('supplier');
  String get role => activeRole; // Compatibility getter

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'phone': phone,
      'roles': roles,
      'activeRole': activeRole,
      'municipality': municipality,
      'postalCode': postalCode,
      'preferredEventTypes': preferredEventTypes,
      'businessName': businessName,
      'warehouseAddress': warehouseAddress,
      'coverageZones': coverageZones,
      'estimatedInventory': estimatedInventory,
      'isVerifiedSupplier': isVerifiedSupplier,
      'profileImageUrl': profileImageUrl,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    final rolesList = map['roles'] != null
        ? (map['roles'] as List).map((e) => e.toString()).toList()
        : [map['role']?.toString() ?? 'client'];

    return UserModel(
      uid: id,
      email: map['email'] ?? '',
      fullName: map['fullName'] ?? '',
      phone: map['phone'] ?? '',
      roles: rolesList,
      activeRole: map['activeRole'] ?? map['role'] ?? (rolesList.isNotEmpty ? rolesList.first : 'client'),
      municipality: map['municipality'] ?? 'Metepec',
      postalCode: map['postalCode'] ?? '52140',
      preferredEventTypes: List<String>.from(map['preferredEventTypes'] ?? []),
      businessName: map['businessName'],
      warehouseAddress: map['warehouseAddress'],
      coverageZones: map['coverageZones'] != null ? List<String>.from(map['coverageZones']) : null,
      estimatedInventory: map['estimatedInventory'],
      isVerifiedSupplier: map['isVerifiedSupplier'] ?? false,
      profileImageUrl: map['profileImageUrl'],
    );
  }

  UserModel copyWith({
    String? email,
    String? fullName,
    String? phone,
    List<String>? roles,
    String? activeRole,
    String? municipality,
    String? postalCode,
    List<String>? preferredEventTypes,
    String? businessName,
    String? warehouseAddress,
    List<String>? coverageZones,
    int? estimatedInventory,
    bool? isVerifiedSupplier,
    String? profileImageUrl,
  }) {
    return UserModel(
      uid: uid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      roles: roles ?? this.roles,
      activeRole: activeRole ?? this.activeRole,
      municipality: municipality ?? this.municipality,
      postalCode: postalCode ?? this.postalCode,
      preferredEventTypes: preferredEventTypes ?? this.preferredEventTypes,
      businessName: businessName ?? this.businessName,
      warehouseAddress: warehouseAddress ?? this.warehouseAddress,
      coverageZones: coverageZones ?? this.coverageZones,
      estimatedInventory: estimatedInventory ?? this.estimatedInventory,
      isVerifiedSupplier: isVerifiedSupplier ?? this.isVerifiedSupplier,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }
}
