import 'package:flutter/material.dart';
import '../../domain/entities/bmi_result_entity.dart';
import '../../domain/repositories/bmi_repository.dart';
import '../models/bmi_model.dart';

class BMIRepositoryImpl implements BMIRepository {
  @override
  BMIResultEntity calculateBMI({
    required double height,
    required double weight,
    required int age,
    required String gender,
  }) {
    // 1. BMI Calculation: Weight (kg) / [Height (m)]^2
    double heightInMeters = height / 100;
    double bmiValue = weight / (heightInMeters * heightInMeters);
    double finalBMI = double.parse(bmiValue.toStringAsFixed(1));

    // 2. Dynamic Status, Colors aur Gauge Position Logic
    String status;
    String recommendation;
    Color statusColor;
    double position;

    if (finalBMI < 18.5) {
      status = "Underweight";
      statusColor = Colors.blue;
      recommendation = "A BMI of $finalBMI is considered underweight. Focus on nutrient-dense foods and strength training.";
      // Gauge position: 0.0 to 0.25 range
      position = (finalBMI / 40).clamp(0.0, 0.25);
    } else if (finalBMI >= 18.5 && finalBMI < 25.0) {
      status = "Normal Weight";
      statusColor = Colors.green;
      recommendation = "A BMI of $finalBMI is in the healthy range. Maintaining a balanced diet and regular physical activity will help you stay within this bracket.";
      // Gauge position: 0.25 to 0.5 range
      position = (finalBMI / 40).clamp(0.26, 0.5);
    } else if (finalBMI >= 25.0 && finalBMI < 30.0) {
      status = "Overweight";
      statusColor = Colors.orange;
      recommendation = "You are in the overweight category. Increasing physical activity and monitoring portions can help.";
      // Gauge position: 0.5 to 0.75 range
      position = (finalBMI / 40).clamp(0.51, 0.75);
    } else {
      status = "Obese";
      statusColor = Colors.red;
      recommendation = "This BMI indicates obesity. We recommend consulting a healthcare provider for personalized health plan.";
      // Gauge position: 0.75 to 1.0 range
      position = (finalBMI / 40).clamp(0.76, 1.0);
    }

    // 3. Dynamic Ideal Weight Range Calculation
    // Formula: BMI 18.5 aur 24.9 ko height ke mutabiq wazan mein convert karna
    double minIdeal = 18.5 * (heightInMeters * heightInMeters);
    double maxIdeal = 24.9 * (heightInMeters * heightInMeters);
    String idealRange = "${minIdeal.toStringAsFixed(0)}kg - ${maxIdeal.toStringAsFixed(0)}kg";

    // 4. Updated Model return karna (Extra fields ke saath)
    return BMIModel(
      bmiValue: finalBMI,
      status: status,
      recommendation: recommendation,
      idealWeightRange: idealRange,
      statusColor: statusColor,
      positionPercentage: position,
    );
  }
}