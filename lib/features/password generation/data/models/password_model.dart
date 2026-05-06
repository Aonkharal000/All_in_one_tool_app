import 'package:equatable/equatable.dart';

class PasswordSettings extends Equatable {
  final int length;
  final bool includeUppercase;
  final bool includeLowercase;
  final bool includeNumbers;
  final bool includeSymbols;
  final String selectedTheme; // 1. Variable define karein (Getter fix)

  const PasswordSettings({
    required this.length,
    required this.includeUppercase,
    required this.includeLowercase,
    required this.includeNumbers,
    required this.includeSymbols,
    this.selectedTheme = "Random", // 2. Constructor mein add karein (Named param fix)
  });

  PasswordSettings copyWith({
    int? length,
    bool? includeUppercase,
    bool? includeLowercase,
    bool? includeNumbers,
    bool? includeSymbols,
    String? selectedTheme,
  }) {
    return PasswordSettings(
      length: length ?? this.length,
      includeUppercase: includeUppercase ?? this.includeUppercase,
      includeLowercase: includeLowercase ?? this.includeLowercase,
      includeNumbers: includeNumbers ?? this.includeNumbers,
      includeSymbols: includeSymbols ?? this.includeSymbols,
      selectedTheme: selectedTheme ?? this.selectedTheme,
    );
  }

  @override
  List<Object?> get props => [length, includeUppercase, includeLowercase, includeNumbers, includeSymbols, selectedTheme];
}