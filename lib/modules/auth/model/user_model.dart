class UserModel {
  UserModel({
    required this.id,
    required this.email,
    required this.role,
    this.name = '',
  });

  String id;
  final String email;
  final String role;
  final String name;

  bool get isAdmin => role == 'admin';

  bool get isUser => role == 'user';

  String get displayName => name.isNotEmpty ? name : email;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_docId'] ?? json['uid'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'email': email, 'role': role, 'name': name};
}
