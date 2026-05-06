import '../../domain/entities/conversion_entity.dart';

class UnitModel extends ConversionEntity {
  UnitModel({
    required super.category,
    required super.fromUnit,
    required super.toUnit,
    required super.value,
  });

  // Agar aap local storage ya API use karein toh JSON conversion kaam aayega
  factory UnitModel.fromJson(Map<String, dynamic> json) {
    return UnitModel(
      category: json['category'],
      fromUnit: json['fromUnit'],
      toUnit: json['toUnit'],
      value: (json['value'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'fromUnit': fromUnit,
      'toUnit': toUnit,
      'value': value,
    };
  }

  // Entity se Model mein convert karne ke liye
  factory UnitModel.fromEntity(ConversionEntity entity) {
    return UnitModel(
      category: entity.category,
      fromUnit: entity.fromUnit,
      toUnit: entity.toUnit,
      value: entity.value,
    );
  }
}