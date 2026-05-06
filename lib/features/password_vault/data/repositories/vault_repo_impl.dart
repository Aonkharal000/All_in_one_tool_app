import 'package:flutter/material.dart';
import '../../domain/repositories/vault_repository.dart';
import '../datasources/vault_local_data_source.dart';
import '../models/password_model.dart';

class VaultRepoImpl implements VaultRepository {
  final VaultLocalDataSource localDataSource;

  VaultRepoImpl({required this.localDataSource});

  @override
  Future<void> savePassword(PasswordModel password) async {
    try {
      await localDataSource.savePassword(password);
      debugPrint("✅ Vault: Password saved successfully for ${password.serviceName}");
    } catch (e) {
      debugPrint("❌ Vault: Error saving password: $e");
      rethrow;
    }
  }

  @override
  Future<List<PasswordModel>> getPasswords() async {
    try {
      final passwords = await localDataSource.getPasswords();
      // Naye passwords ko top par dikhane ke liye reverse logic
      return passwords.reversed.toList();
    } catch (e) {
      debugPrint("❌ Vault: Error fetching passwords: $e");
      return [];
    }
  }

  @override
  // ✅ UPDATED: int index ko String id se replace kiya gaya hai
  Future<void> deletePassword(String id) async {
    try {
      // DataSource ko bhi String ID pass karein
      await localDataSource.deletePassword(id);
      debugPrint("✅ Vault: Item deleted with ID: $id");
    } catch (e) {
      debugPrint("❌ Vault: Error deleting password with ID $id: $e");
      rethrow;
    }
  }
}