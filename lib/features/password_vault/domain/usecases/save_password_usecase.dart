import '../repositories/vault_repository.dart';
import '../../data/models/password_model.dart';

class SavePasswordUseCase {
  final VaultRepository repository;

  SavePasswordUseCase(this.repository);

  Future<void> call(PasswordModel password) async {
    return await repository.savePassword(password);
  }
}
