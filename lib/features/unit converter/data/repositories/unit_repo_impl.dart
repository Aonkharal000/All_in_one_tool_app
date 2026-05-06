import '../../domain/entities/conversion_entity.dart';
import '../../domain/repositories/unit_repository.dart';

class UnitRepositoryImpl implements UnitRepository {
  @override
  double convert(ConversionEntity conversion) {
    if (conversion.value == 0) return 0.0;

    switch (conversion.category) {
      case 'Length':
        return _convertLength(conversion);
      case 'Weight':
        return _convertWeight(conversion);
      case 'Temperature':
        return _convertTemperature(conversion);
      default:
        return conversion.value;
    }
  }

  double _convertLength(ConversionEntity params) {
    final Map<String, double> unitToMeter = {
      "Meters": 1.0,
      "Kilometers": 1000.0,
      "Feet": 0.3048,
      "Inches": 0.0254,
      "Centimeters": 0.01,
    };

    double meters = params.value * (unitToMeter[params.fromUnit] ?? 1.0);
    return meters / (unitToMeter[params.toUnit] ?? 1.0);
  }

  double _convertWeight(ConversionEntity params) {
    final Map<String, double> unitToKg = {
      "Kilograms": 1.0,
      "Grams": 0.001,
      "Pounds": 0.453592,
      "Ounces": 0.0283495,
    };

    double kg = params.value * (unitToKg[params.fromUnit] ?? 1.0);
    return kg / (unitToKg[params.toUnit] ?? 1.0);
  }

  double _convertTemperature(ConversionEntity params) {
    if (params.fromUnit == params.toUnit) return params.value;

    double celsius;
    // Step 1: Convert anything to Celsius
    if (params.fromUnit == "Fahrenheit") {
      celsius = (params.value - 32) * 5 / 9;
    } else if (params.fromUnit == "Kelvin") {
      celsius = params.value - 273.15;
    } else {
      celsius = params.value;
    }

    // Step 2: Convert Celsius to target unit
    if (params.toUnit == "Fahrenheit") {
      return (celsius * 9 / 5) + 32;
    } else if (params.toUnit == "Kelvin") {
      return celsius + 273.15;
    } else {
      return celsius;
    }
  }
}