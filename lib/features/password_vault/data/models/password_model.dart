import 'package:hive/hive.dart';

part 'password_model.g.dart';

@HiveType(typeId: 1)
class PasswordModel extends HiveObject {

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String serviceName;

  @HiveField(2)
  final String userName;

  @HiveField(3)
  final String password;

  @HiveField(4)
  final DateTime createdAt;

  PasswordModel({
    required this.id,
    required this.serviceName,
    required this.userName,
    required this.password,
    required this.createdAt,
  });

  // --- COPYWITH ---
  // Hive objects usually final hote hain, isliye update ke liye copyWith best hai
  PasswordModel copyWith({
    String? id,
    String? serviceName,
    String? userName,
    String? password,
    DateTime? createdAt,
  }) {
    return PasswordModel(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      userName: userName ?? this.userName,
      password: password ?? this.password,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // --- FACTORY FOR NEW ENTRIES ---
  // Isse UI side par code bohot saaf (clean) ho jata hai
  factory PasswordModel.create({
    required String service,
    required String user,
    required String pass,
  }) {
    return PasswordModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(), // Mazeed unique ID
      serviceName: service,
      userName: user,
      password: pass,
      createdAt: DateTime.now(),
    );
  }
}