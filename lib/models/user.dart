import 'json_util.dart';

class User {
  final int id;
  final String nama;
  final String email;
  final String role;
  final String token;

  const User({
    required this.id,
    required this.nama,
    required this.email,
    required this.role,
    required this.token,
  });

  bool get isAdmin => role == 'admin';

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: toInt(j['id']),
        nama: (j['nama'] ?? '').toString(),
        email: (j['email'] ?? '').toString(),
        role: (j['role'] ?? 'user').toString(),
        token: (j['token'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'email': email,
        'role': role,
        'token': token,
      };
}