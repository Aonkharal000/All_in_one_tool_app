import '../../data/models/password_model.dart';
import '../entities/password_settings.dart';

abstract class PasswordRepository {
  String generatePassword(PasswordSettings settings);
}