import 'package:equatable/equatable.dart';
import '../../data/models/password_model.dart';

abstract class VaultState extends Equatable {
  @override
  List<Object?> get props => [];
}

class VaultInitial extends VaultState {}

class VaultLoading extends VaultState {}

class VaultLoaded extends VaultState {
  final List<PasswordModel> passwords;

  VaultLoaded(this.passwords);

  @override
  List<Object?> get props => [passwords, DateTime.now()]; // DateTime force refresh ke liye hai
}

class VaultError extends VaultState {
  final String message;
  VaultError(this.message);

  @override
  List<Object?> get props => [message];
}