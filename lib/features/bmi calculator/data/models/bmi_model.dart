import 'package:flutter/material.dart';
import '../../domain/entities/bmi_result_entity.dart';

class BMIModel extends BMIResultEntity {
  // Design ke liye extra fields
  final Color statusColor;
  final double positionPercentage; // Gauge indicator ki position (0.0 to 1.0)

  BMIModel({
    required super.bmiValue,
    required super.status,
    required super.recommendation,
    required super.idealWeightRange,
    required this.statusColor,
    required this.positionPercentage,
  });

  // --- Factory Method for Calculation Logic ---
  factory BMIModel.calculate({
    required double height, // in cm
    required double weight, // in kg
  }) {
    double bmi = weight / ((height / 100) * (height / 100));
    String status;
    String recommendation;
    String idealWeightRange;
    Color color;
    double position;

    // Logic based on BMI standards
    if (bmi < 18.5) {
      status = "Underweight";
      recommendation = "You are in the underweight range. Consider a balanced diet to reach a healthy weight.";
      color = Colors.blue;
      position = (bmi / 40).clamp(0.0, 0.25);
    } else if (bmi >= 18.5 && bmi < 25.0) {
      status = "Normal Weight";
      recommendation = "A BMI of ${bmi.toStringAsFixed(1)} is considered in the healthy range. Maintaining a balanced diet and regular physical activity will help you stay within this bracket.";
      color = Colors.green;
      position = (bmi / 40).clamp(0.26, 0.5);
    } else if (bmi >= 25.0 && bmi < 30.0) {
      status = "Overweight";
      recommendation = "You are slightly above the healthy range. Regular exercise and mindful eating can help.";
      color = Colors.orange;
      position = (bmi / 40).clamp(0.51, 0.75);
    } else {
      status = "Obese";
      recommendation = "Your BMI indicates obesity. It is recommended to consult a healthcare provider for a personalized health plan.";
      color = Colors.red;
      position = (bmi / 40).clamp(0.76, 1.0);
    }

    // Ideal weight calculation (Simplified Devine Formula)
    double minIdeal = 18.5 * ((height / 100) * (height / 100));
    double maxIdeal = 24.9 * ((height / 100) * (height / 100));
    idealWeightRange = "${minIdeal.toStringAsFixed(0)}kg - ${maxIdeal.toStringAsFixed(0)}kg";

    return BMIModel(
      bmiValue: double.parse(bmi.toStringAsFixed(1)),
      status: status,
      recommendation: recommendation,
      idealWeightRange: idealWeightRange,
      statusColor: color,
      positionPercentage: position,
    );
  }

  // --- Database / API Serialization ---
  Map<String, dynamic> toJson() {
    return {
      'bmiValue': bmiValue,
      'status': status,
      'recommendation': recommendation,
      'idealWeightRange': idealWeightRange,
      'colorValue': statusColor.value, // Color ko save karne ke liye
    };
  }

  factory BMIModel.fromJson(Map<String, dynamic> json) {
    return BMIModel(
      bmiValue: json['bmiValue'],
      status: json['status'],
      recommendation: json['recommendation'],
      idealWeightRange: json['idealWeightRange'],
      statusColor: Color(json['colorValue'] ?? Colors.blue.value),
      positionPercentage: (json['bmiValue'] / 40).clamp(0.0, 1.0),
    );
  }
}