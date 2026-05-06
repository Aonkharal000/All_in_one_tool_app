import 'package:equatable/equatable.dart';
import '../../data/models/password_model.dart';

abstract class VaultEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadVault extends VaultEvent {}

class AddPassword extends VaultEvent {
  final PasswordModel password;
  AddPassword(this.password);

  @override
  List<Object?> get props => [password];
}

class DeletePassword extends VaultEvent {
  // Yahan 'int index' ko 'String id' mein tabdeel kar diya hai
  final String id;
  DeletePassword(this.id);

  @override
  List<Object?> get props => [id];
}