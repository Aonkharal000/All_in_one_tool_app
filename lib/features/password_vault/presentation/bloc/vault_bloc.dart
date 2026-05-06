import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart'; // Hive check ke liye
import '../../domain/usecases/save_password_usecase.dart';
import '../../domain/usecases/get_passwords_usecase.dart';
import '../../domain/usecases/delete_password_usecase.dart';
import '../../data/models/password_model.dart';
import 'vault_event.dart';
import 'vault_state.dart';

class VaultBloc extends Bloc<VaultEvent, VaultState> {
  final SavePasswordUseCase savePasswordUseCase;
  final GetPasswordsUseCase getPasswordsUseCase;
  final DeletePasswordUseCase deletePasswordUseCase;

  VaultBloc({
    required this.savePasswordUseCase,
    required this.getPasswordsUseCase,
    required this.deletePasswordUseCase,
  }) : super(VaultInitial()) {

    // --- 1. LOAD VAULT ---
    on<LoadVault>((event, emit) async {
      emit(VaultLoading());

      // Safety Check: Registration verify karein
      if (!Hive.isAdapterRegistered(1)) {
        emit(VaultError("Critical Error: PasswordModelAdapter is not registered."));
        return;
      }

      try {
        final passwords = await getPasswordsUseCase.call();
        // Sorting: Newest entry top par dikhane ke liye
        final sortedList = List<PasswordModel>.from(passwords)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        emit(VaultLoaded(sortedList));
      } catch (e) {
        emit(VaultError("Data load error: $e"));
      }
    });

    // --- 2. ADD / UNDO PASSWORD ---
    on<AddPassword>((event, emit) async {
      try {
        // Step A: Save to Hive
        await savePasswordUseCase.call(event.password);

        // Step B: Fetch fresh list and emit
        final passwords = await getPasswordsUseCase.call();
        final sortedList = List<PasswordModel>.from(passwords)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        emit(VaultLoaded(sortedList));
      } catch (e) {
        // Yahan "Unknown Type" error catch hoga agar adapter fail hua
        emit(VaultError("Action fail: $e"));
      }
    });

    // --- 3. DELETE PASSWORD (Optimistic UI) ---
    on<DeletePassword>((event, emit) async {
      final currentState = state;

      if (currentState is VaultLoaded) {
        // Step A: Backup for recovery
        final backupList = List<PasswordModel>.from(currentState.passwords);

        // Step B: Optimistic UI - Foran list se hata dein (No lag)
        final tempFilteredList = backupList.where((p) => p.id != event.id).toList();
        emit(VaultLoaded(tempFilteredList));

        try {
          // Step C: Actual DB Deletion
          await deletePasswordUseCase.call(event.id);

          // Note: Yahan dobara fetch karne ki zaroorat nahi agar operation successful hai,
          // kyunke tempFilteredList already state mein hai.
          // Lekin verification ke liye aap fetch kar sakte hain:
          // final verified = await getPasswordsUseCase.call();
          // emit(VaultLoaded(verified));

        } catch (e) {
          // Step D: Recovery - Agar DB fail hua toh backup wapas layein
          emit(VaultLoaded(backupList));
          emit(VaultError("Database deletion failed: $e"));
        }
      }
    });
  }
}