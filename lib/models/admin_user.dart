class AdminUser {
  final int? id;
  final String username;
  final String email;
  final String password; // In production, this should be hashed
  final String role;
  final DateTime createdAt;
  final DateTime lastLogin;
  final bool isActive;

  AdminUser({
    this.id,
    required this.username,
    required this.email,
    required this.password,
    required this.role,
    required this.createdAt,
    required this.lastLogin,
    required this.isActive,
  });

  // Convert AdminUser to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'password': password,
      'role': role,
      'created_at': createdAt.toIso8601String(),
      'last_login': lastLogin.toIso8601String(),
      'is_active': isActive ? 1 : 0,
    };
  }

  // Create AdminUser from Map (from database)
  factory AdminUser.fromMap(Map<String, dynamic> map) {
    return AdminUser(
      id: map['id'],
      username: map['username'],
      email: map['email'],
      password: map['password'],
      role: map['role'],
      createdAt: DateTime.parse(map['created_at']),
      lastLogin: DateTime.parse(map['last_login']),
      isActive: map['is_active'] == 1,
    );
  }

  // Create a copy of AdminUser with updated fields
  AdminUser copyWith({
    int? id,
    String? username,
    String? email,
    String? password,
    String? role,
    DateTime? createdAt,
    DateTime? lastLogin,
    bool? isActive,
  }) {
    return AdminUser(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  String toString() {
    return 'AdminUser(id: $id, username: $username, email: $email, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AdminUser && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
