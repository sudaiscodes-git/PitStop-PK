enum UserRole { customer, provider, admin }

class UserModel {
  final String uid;
  final String name;
  final String phoneNumber;
  final String? email;
  final UserRole role;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.phoneNumber,
    this.email,
    required this.role,
    required this.createdAt,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'phoneNumber': phoneNumber,
        'email': email,
        'role': role.name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) => UserModel(
        uid: documentId,
        name: map['name'] ?? '',
        phoneNumber: map['phoneNumber'] ?? '',
        email: map['email'],
        role: UserRole.values.firstWhere(
          (e) => e.name == map['role'],
          orElse: () => UserRole.customer,
        ),
        createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      );
}
