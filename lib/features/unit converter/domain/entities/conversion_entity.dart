class ConversionEntity {
  final String category; // e.g., 'Length', 'Weight'
  final String fromUnit;
  final String toUnit;
  final double value;

  ConversionEntity({
    required this.category,
    required this.fromUnit,
    required this.toUnit,
    required this.value,
  });
}