import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/conversion_entity.dart';
import '../../domain/usecases/get_converted_unit.dart';
import 'unit_event.dart';
import 'unit_state.dart';

class UnitBloc extends Bloc<UnitEvent, UnitState> {
  final GetConvertedUnit getConvertedUnit;

  UnitBloc(this.getConvertedUnit) : super(UnitState.initial()) {
    on<UnitValueChanged>(_onValueChanged);
    on<CategoryChanged>(_onCategoryChanged);
    on<ToggleKeypad>(_onToggleKeypad);
    on<UnitsSwapped>(_onUnitsSwapped);
    on<FromUnitChanged>(_onFromUnitChanged);
    on<ToUnitChanged>(_onToUnitChanged);
    on<NumberPressed>(_onNumberPressed);
    on<DeletePressed>(_onDeletePressed);
  }

  void _onToggleKeypad(ToggleKeypad event, Emitter<UnitState> emit) {
    emit(state.copyWith(isKeypadVisible: event.isVisible));
  }

  void _onNumberPressed(NumberPressed event, Emitter<UnitState> emit) {
    String currentInput = state.inputValue;

    if (event.value == "." && currentInput.contains(".")) return;

    if (currentInput == "0" && event.value != ".") {
      currentInput = event.value;
    } else {
      currentInput += event.value;
    }

    _triggerConversion(currentInput, emit);
  }

  void _onDeletePressed(DeletePressed event, Emitter<UnitState> emit) {
    String currentInput = state.inputValue;

    if (currentInput.isNotEmpty) {
      currentInput = currentInput.substring(0, currentInput.length - 1);
    }

    _triggerConversion(currentInput, emit);
  }

  void _onUnitsSwapped(UnitsSwapped event, Emitter<UnitState> emit) {
    final newFrom = state.toUnit;
    final newTo = state.fromUnit;

    emit(state.copyWith(fromUnit: newFrom, toUnit: newTo));
    _triggerConversion(state.inputValue, emit);
  }

  void _onFromUnitChanged(FromUnitChanged event, Emitter<UnitState> emit) {
    emit(state.copyWith(fromUnit: event.newUnit));
    _triggerConversion(state.inputValue, emit);
  }

  void _onToUnitChanged(ToUnitChanged event, Emitter<UnitState> emit) {
    emit(state.copyWith(toUnit: event.newUnit));
    _triggerConversion(state.inputValue, emit);
  }

  void _onValueChanged(UnitValueChanged event, Emitter<UnitState> emit) {
    _triggerConversion(event.newValue, emit);
  }

  // --- SAFE CONVERSION LOGIC ---
  void _triggerConversion(String input, Emitter<UnitState> emit) {
    // Input agar khali hai ya sirf dot hai toh output 0 dikhayein
    if (input.isEmpty || input == ".") {
      emit(state.copyWith(inputValue: input, outputValue: "0"));
      return;
    }

    try {
      double numericValue = double.tryParse(input) ?? 0.0;

      // UseCase call (Humne execute ki jagah call method use kiya hai)
      final result = getConvertedUnit(ConversionEntity(
        category: state.category,
        fromUnit: state.fromUnit,
        toUnit: state.toUnit,
        value: numericValue,
      ));

      // Precision aur Formatting logic
      String formattedOutput = result.isFinite
          ? result.toStringAsFixed(2).replaceAll(RegExp(r'\.00$'), '')
          : "0";

      emit(state.copyWith(
        inputValue: input,
        outputValue: formattedOutput,
      ));
    } catch (e) {
      emit(state.copyWith(inputValue: input, outputValue: "Error"));
    }
  }

  void _onCategoryChanged(CategoryChanged event, Emitter<UnitState> emit) {
    String defaultFrom = "Meters";
    String defaultTo = "Feet";

    switch (event.newCategory) {
      case "Weight":
        defaultFrom = "Kilograms";
        defaultTo = "Pounds";
        break;
      case "Temperature":
        defaultFrom = "Celsius";
        defaultTo = "Fahrenheit";
        break;
      case "Volume":
        defaultFrom = "Liters";
        defaultTo = "Gallons";
        break;
      case "Length":
        defaultFrom = "Meters";
        defaultTo = "Feet";
        break;
    }

    // Category change par UI ko reset karein taake purana input confuse na kare
    emit(state.copyWith(
      category: event.newCategory,
      fromUnit: defaultFrom,
      toUnit: defaultTo,
      inputValue: "0",
      outputValue: "0",
      isKeypadVisible: false,
    ));
  }
}