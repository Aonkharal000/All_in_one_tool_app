import 'dart:math';
import 'package:all_tool1_app/core/constants/password_themes.dart';
import '../../data/models/password_model.dart';
import '../repositories/password_repository.dart';

class GeneratePasswordUsecase {
  final PasswordRepository repository;

  // Constructor
  GeneratePasswordUsecase(this.repository);

  String execute(PasswordSettings settings) {
    // 1. If 'Random' theme is selected, use standard repository logic
    if (settings.selectedTheme == "Random") {
      return repository.generatePassword(settings);
    }

    // 2. For specific themes (Animal, Car, etc.), use themed logic
    return _generateThemedPassword(settings);
  }

  String _generateThemedPassword(PasswordSettings settings) {
    final random = Random();
    final List<String> themeWords = PasswordThemeData.getListByTheme(settings.selectedTheme);

    // Safety check: Fallback if list is empty
    if (themeWords.isEmpty) return repository.generatePassword(settings);

    // Select a base word
    String word = themeWords[random.nextInt(themeWords.length)];

    // 1. Uppercase Logic
    word = settings.includeUppercase ? word.toUpperCase() : word.toLowerCase();

    // 2. Numbers Logic
    String numberPart = "";
    if (settings.includeNumbers) {
      numberPart = random.nextInt(999).toString().padLeft(2, '0');
    }

    // 3. Symbols Logic
    String symbolPart = "";
    if (settings.includeSymbols) {
      const symbols = "!@#\$%&*";
      symbolPart = symbols[random.nextInt(symbols.length)];
    }

    // Combine parts
    String password = "$word$symbolPart$numberPart";

    // 4. Exact Length Adjustment (Padding)
    if (password.length < settings.length) {
      const extraChars = "abcdefghijklmnopqrstuvwxyz0123456789!@#\$%";
      int remaining = settings.length - password.length;
      String padding = List.generate(
          remaining,
              (index) => extraChars[random.nextInt(extraChars.length)]
      ).join();
      password += padding;
    }

    // 5. Final Trim (if too long)
    if (password.length > settings.length) {
      password = password.substring(0, settings.length);
    }

    return password;
  }
}