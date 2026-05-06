import 'package:equatable/equatable.dart';

class CurrencyEntity extends Equatable {
  final String code; // e.g., "USD"
  final String name; // e.g., "United States Dollar"
  final String flag; // Emoji ya asset path
  final double rate; // 👈 Naya field: Base currency (e.g. USD) ke muqable iska rate

  const CurrencyEntity({
    required this.code,
    required this.name,
    required this.flag,
    required this.rate, // 👈 Constructor mein add kiya
  });

  // Equatable properties: rate ko bhi shamil karein taake data change hone par UI update ho
  @override
  List<Object?> get props => [code, name, flag, rate];

  @override
  bool get stringify => true;
}