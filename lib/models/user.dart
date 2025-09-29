class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final String branch;
  final DateTime createdAt;
  final bool isActive;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.branch,
    required this.createdAt,
    this.isActive = true,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
      branch: json['branch'],
      createdAt: DateTime.parse(json['createdAt']),
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'branch': branch,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? branch,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      branch: branch ?? this.branch,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

enum UserRole {
  admin,
  chief,
  warehouse,
  control,
  staff,
  supervisor,
  purchase;

  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.chief:
        return 'Chief';
      case UserRole.warehouse:
        return 'Warehouse';
      case UserRole.control:
        return 'Control';
      case UserRole.staff:
        return 'Staff';
      case UserRole.supervisor:
        return 'Supervisor';
      case UserRole.purchase:
        return 'Purchase';
    }
  }

  List<String> get permissions {
    switch (this) {
      case UserRole.admin:
        return ['create', 'edit', 'delete', 'view', 'approve', 'reject', 'manage_users'];
      case UserRole.chief:
        return ['create', 'edit', 'delete', 'view', 'cancel'];
      case UserRole.warehouse:
        return ['view', 'edit_available_quantities'];
      case UserRole.control:
        return ['view', 'edit_consumed_quantities'];
      case UserRole.staff:
        return ['create', 'view', 'submit'];
      case UserRole.supervisor:
        return ['view'];
      case UserRole.purchase:
        return ['view', 'receive'];
    }
  }
}
