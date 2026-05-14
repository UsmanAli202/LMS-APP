import 'package:hive/hive.dart';

class User extends HiveObject {
  final String username;
  final String password;
  final String email;
  final String name;
  final String role; // 'teacher' or 'student'

  User({
    required this.username,
    required this.password,
    required this.email,
    required this.name,
    required this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'password': password,
      'email': email,
      'name': name,
      'role': role,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      username: map['username'] as String,
      password: map['password'] as String,
      email: map['email'] as String,
      name: map['name'] as String,
      role: map['role'] as String? ?? 'student',
    );
  }
}

class UserAdapter extends TypeAdapter<User> {
  @override
  final int typeId = 0;

  @override
  User read(BinaryReader reader) {
    return User.fromMap(Map<String, dynamic>.from(reader.readMap()));
  }

  @override
  void write(BinaryWriter writer, User obj) {
    writer.writeMap(obj.toMap());
  }
}

