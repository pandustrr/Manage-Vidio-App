class UserModel {
  final String username;
  final String password; // hashed
  final String whatsapp;
  final String role;

  UserModel({
    required this.username,
    required this.password,
    required this.whatsapp,
    this.role = 'user',
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'password': password,
      'whatsapp': whatsapp,
      'role': role,
    };
  }

  factory UserModel.fromMap(Map<dynamic, dynamic> map) {
    return UserModel(
      username: map['username'] ?? '',
      password: map['password'] ?? '',
      whatsapp: map['whatsapp'] ?? '',
      role: map['role'] ?? 'user',
    );
  }
}
