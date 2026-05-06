import '../repositories/vault_repository.dart';

class DeletePasswordUseCase {
  final VaultRepository repository;

  DeletePasswordUseCase(this.repository);

  /// Unique ID ke zariye password delete karne ke liye
  /// Humne 'int index' ko 'String id' se replace kar diya hai
  Future<void> call(String id) async {
    return await repository.deletePassword(id);
  }
}