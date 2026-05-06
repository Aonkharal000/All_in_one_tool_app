import '../../data/models/password_model.dart';

abstract class VaultRepository {
  /// Saare saved passwords fetch karne ke liye
  Future<List<PasswordModel>> getPasswords();

  /// Naya password save karne ya existing ko update karne ke liye
  Future<void> savePassword(PasswordModel password);

  /// Unique ID ke zariye specific password delete karne ke liye
  /// Humne 'int index' ko 'String id' mein tabdeel kar diya hai
  Future<void> deletePassword(String id);
}