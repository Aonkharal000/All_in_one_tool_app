import 'dart:math';
import '../../domain/entities/password_settings.dart';
import '../../domain/repositories/password_repository.dart';
import '../models/password_model.dart';

class PasswordRepositoryImpl implements PasswordRepository {
  @override
  String generatePassword(PasswordSettings settings) {
    const uppercaseChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const lowercaseChars = 'abcdefghijklmnopqrstuvwxyz';
    const numberChars = '0123456789';
    const symbolChars = '!@#\$%^&*()_+-=[]{}|;:,.<>?';

    String allowedChars = '';
    if (settings.includeUppercase) allowedChars += uppercaseChars;
    if (settings.includeLowercase) allowedChars += lowercaseChars;
    if (settings.includeNumbers) allowedChars += numberChars;
    if (settings.includeSymbols) allowedChars += symbolChars;

    // Default if nothing selected
    if (allowedChars.isEmpty) {
      allowedChars = lowercaseChars + numberChars;
    }

    final Random random = Random();
    return List.generate(
      settings.length,
          (index) => allowedChars[random.nextInt(allowedChars.length)],
    ).join('');
  }
}