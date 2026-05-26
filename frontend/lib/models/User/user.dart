class User {
  final String id;
  final String username;
  final String email;
  final String userRole;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.userRole,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      userRole: (json['user_role'] ?? json['user_role'] ?? 'patient').toString().toLowerCase(),
    );
  }
}