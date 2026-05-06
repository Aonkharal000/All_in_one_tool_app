class BMIResultEntity {
  final double bmiValue;
  final String status;
  final String recommendation;
  final String idealWeightRange;

  BMIResultEntity({
    required this.bmiValue,
    required this.status,
    required this.recommendation,
    required this.idealWeightRange,
  });
}