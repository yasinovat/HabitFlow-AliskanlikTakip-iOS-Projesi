class User {
  final int id;
  final String email;
  final bool isAdmin;
  final String? createdAt;
  final int? habitsCount;

  User({
    required this.id,
    required this.email,
    required this.isAdmin,
    this.createdAt,
    this.habitsCount,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      isAdmin: json['is_admin'] ?? false,
      createdAt: json['created_at'],
      habitsCount: json['habits_count'],
    );
  }
}
