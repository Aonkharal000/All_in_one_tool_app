import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// --- Theme Events ---
// Ye events batate hain ke humein theme ke saath kya karna hai
abstract class ThemeEvent {}

class ToggleThemeEvent extends ThemeEvent {}

// --- Theme Bloc ---
// ThemeMode state handle karta hai (light ya dark)
class ThemeBloc extends Bloc<ThemeEvent, ThemeMode> {
  ThemeBloc() : super(ThemeMode.light) {

    // Jab ToggleThemeEvent trigger hoga, ye logic chalega
    on<ToggleThemeEvent>((event, emit) {
      if (state == ThemeMode.light) {
        emit(ThemeMode.dark);
      } else {
        emit(ThemeMode.light);
      }
    });
  }
}