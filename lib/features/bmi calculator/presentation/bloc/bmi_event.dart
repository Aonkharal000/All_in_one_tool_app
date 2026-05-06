abstract class BMIEvent {}

class CalculateBMIEvent extends BMIEvent {
  final double height;
  final double weight;
  final int age;
  final String gender;
  final bool isMetric;
  CalculateBMIEvent({required this.height, required this.weight, required this.age, required this.gender, required this.isMetric});
}