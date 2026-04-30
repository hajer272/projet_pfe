class User {
  final String id;
  final String username;
  final String email;
  final String user_role;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.user_role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      user_role: (json['user_role'] ?? 'patient').toString().toLowerCase(),
    );
  }
}