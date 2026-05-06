import '../../domain/entities/currency_entity.dart';

class CurrencyModel extends CurrencyEntity {
  const CurrencyModel({
    required super.code,
    required super.name,
    required super.flag,
    required super.rate, // 👈 Rate ko constructor mein shamil kiya
  });

  // API se aane wale data ke liye factory constructor
  factory CurrencyModel.fromJson(Map<String, dynamic> json) {
    return CurrencyModel(
      code: json['code'] ?? "",
      name: json['name'] ?? "",
      flag: json['flag'] ?? "",
      rate: (json['rate'] ?? 1.0).toDouble(), // 👈 Rate ko double mein convert karna zaroori hai
    );
  }

  // Agar aapko object ko wapas JSON mein badalna ho (Local storage ke liye)
  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'flag': flag,
      'rate': rate,
    };
  }
}