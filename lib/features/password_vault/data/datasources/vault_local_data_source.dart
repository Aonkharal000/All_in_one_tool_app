import 'package:hive_flutter/hive_flutter.dart';
// ❌ Purana relative import hata diya taake conflict na ho
import 'package:all_tool1_app/features/password_vault/data/models/password_model.dart';

abstract class VaultLocalDataSource {
  Future<List<PasswordModel>> getPasswords();
  Future<void> savePassword(PasswordModel password);
  Future<void> deletePassword(String id);
}

class VaultLocalDataSourceImpl implements VaultLocalDataSource {
  final String _boxName = 'vault_box';

  // Box ko type-safe handle karne ke liye
  Future<Box<PasswordModel>> _getBox() async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<PasswordModel>(_boxName);
    }
    return await Hive.openBox<PasswordModel>(_boxName);
  }

  @override
  Future<List<PasswordModel>> getPasswords() async {
    try {
      final box = await _getBox();
      final list = box.values.toList();
      // Sorting logic: Newest at the top
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    } catch (e) {
      throw Exception("Data fetch fail: $e");
    }
  }

  @override
  Future<void> savePassword(PasswordModel password) async {
    try {
      final box = await _getBox();

      // Double Check: Register check logic
      if (!Hive.isAdapterRegistered(1)) {
        print("⚠️ Warning: Adapter ID 1 was not registered in main.dart");
      }

      // .put use kar rahe hain kyunke hamare paas apni Unique ID hai
      await box.put(password.id, password);
      print("✅ Password saved successfully in Hive");

    } catch (e) {
      print("❌ Vault Error: $e");
      throw Exception("Data save fail: $e");
    }
  }

  @override
  Future<void> deletePassword(String id) async {
    try {
      final box = await _getBox();
      await box.delete(id);
      print("🗑️ Password deleted: $id");
    } catch (e) {
      throw Exception("Data delete fail: $e");
    }
  }
}