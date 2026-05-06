import '../../data/models/password_model.dart';
import '../repositories/vault_repository.dart';

class GetPasswordsUseCase {
  final VaultRepository repository;

  GetPasswordsUseCase(this.repository);

  Future<List<PasswordModel>> call() async {
    // Purana naam 'getAllPasswords' tha, ab 'getPasswords' karein
    return await repository.getPasswords();
  }
}